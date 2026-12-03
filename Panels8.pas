(*****************************************************************************

  Panels 8
    Unit version 3.47

  This unit holds special routines designed to rapidly draw perspective
  corrected 3D-panels on 8 bit palette mapped Z_buffered image planes. It also
  allows the use of multiple threads to take advantage of SMP machines.

  Purpose:
    3D graphics require very fast rendering routines to quickly produce
    images.  This unit attempts to render the given 3D panels as quickly as
    possible while still maintaining accuracy and versitility.

  How it works:
      This unit draws panels on the given image plane by rendering them from
    top to bottom.  The panels are produced as quickly as possible to avoid
    any unnecessary delay caused by having to re-draw points already rendered.
    To increase speed, the routines are as completely self contained as
    possible.  There are two modes that this unit works in.  In the normal
    mode the thread itself takes care of rendering the panel.  In the multi-
    threaded mode, each routine has it's own dedicated thread that handles the
    rendering with a certain limitation; this being that only one of a
    particular kind of panel can be rendered at any given time.

      In multi-thread mode, each routine invokes it's own dedicated thread to
    draw the panel. This enables the routines to work on as many images as
    practically possible.
      This arrangement would be ideal, if each call would generate it's own
    seperate thread to perform the operation, however the system overhead for
    starting a new thread creates a stiff performance penalty.
      The method I chose circumvents that penalty to a degree via using a
    single thread which simple waits until it's needed and then being called
    into action.
      Using blocked semaphores takes almost no extra processor cycles and
    ensures quick operation.
      Another possible problem crops up when using seperate threads and that
    is image access.  If multiple threads were all waiting to access the image
    there may be certain situations when the image is displayed before all the
    threads can have access.  In a 3D animation loop, this would mean there
    would be dropped panels from one image and extra panels in the succeeding
    one.  For this reason the calling thread must remain blocked until the
    rendering thread has complete control of the image.
      Finally this method does not work well when multiple threads are working
    on seperate images and both need to draw the same kind of panel at the
    same time.  In this arrangement, one thread must remain blocked until the
    working thread finishes the panel before the other can go ahead.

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
    To ensure good performance a compromise was made in this unit.  This has
      mostly to do with image access.  In a multi-threaded environment all
      threads must have access to the resources for maximum versitility and
      this can create many problems if extra precautions aren't taken.  These
      routines are designed to wait until the threads have taken possession
      of the rendering information, but not after the image resources have
      been reserved or completed.

  Versions:
    1.00 - original version.
    1.10 - converted fixed point variables to floating point.
    1.20 - Added support for Windos95.
    1.21 - Fixed several bugs.
    1.22 - Expanded panel routine to use full 32bit accuracy in 16-bit code.
    1.30 - Added additional optimizing code to skip pre-filling.
    1.40 - Added new routines for gouraud shading.
    1.50 - Corrected Z-buffer rendering errors.
    1.51 - Adjusted code for more speed.
    1.52 - Added code for Virtual Pascal
    1.60 - Updated code to work with improved units.
    2.00 - Seperated shading code to save space.
    2.10 - Updated code to work with updated image unit.
    3.00 - Upgraded code to work like PanelsT
    3.10 - Added additional code to support Free Pascal compiler.
    3.20 - Updated code to use Threads unit.
    3.30 - Updated code use Trace unit and other enhancements.
    3.40 - Updated code for Delphi and Windows64/Linux64.
    3.41 - Updated code to fix elusive Multi-thread memory allocation problem.
    3.42 - Updated code to eliminate internal error freezing the exit chain.
    3.43 - Updated code for better exception handling.
    3.44 - Updated code for tracing.
    3.45 - Updated exit routine to reduce size & various updates.
    3.46 - Minor updates to reduce code size.
    3.47 - Updated code for faster performance.

  Authors:
    Paul Renaud - 2026, 2015-2023, 2003-1999.

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64).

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

Unit Panels8;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+,N+,R-}  { Set up unit for overlay & Numeric co-processor }
   {$EndIf}

    Uses
      MiscBase;  { for Delphi }

(***************************************

  Procedure:  Generate shade table.

    This procedure generates the shade
    table that's used by the panels
    system for depth coloring.  This
    allows for the illusion of depth and
    fogging effects.

***************************************)

    Procedure Generate_Shade_Table( Far_Color: LongInt );

(*************************************************

  Procedure:  Start background Panel threads.

    This procedure starts the background panel
    drawing threads and should only be called
    once.  It halts the program if an error occurs.
    This routine allocates a large portion of the
    heap for the buffers so please take note of
    this.

*************************************************)

    Procedure Start_Background_Panel_Threads;

(***************************************

  Procedure:  Draw color outline 3-D.

    This procedure draws the outline of
    the given polygon on the supplied
    Z-buffered image plane using the
    given color.  It's tremendously
    useful for wireframes and such.

***************************************)

    Procedure Draw_Color_Outline_3D( Image: Pointer; Var X, Y, Z; Points, Color: LongInt );

(***************************************

  Procedure:  Draw color panel 3-D.

    This procedure draws a color panel
    on the supplied Z-buffered image
    plane using the given color.  It
    doesn't perform depth shading which
    makes it faster then the counter-
    part.  It will be especially useful
    for objects emmiting light such as
    distant stars, fires, or windows at
    night.

***************************************)

    Procedure Draw_Color_Panel_3D( Image: Pointer; Var X, Y, Z; Points, Color: LongInt );

(***************************************

  Procedure:  Draw color panel 3-D depth.

    This procedure draws a color panel
    on the supplied Z-buffered image
    plane using the given color taking
    depth shading into account.  The
    further away the object is, the more
    it will blend into the Shade_Table's
    far color.

***************************************)

    Procedure Draw_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z; Points, Color: LongInt );

(***************************************

  Procedure:  Draw gouraud panel 3-D.

    This procedure draws a gouraud
    shaded color panel on the supplied
    Z-buffered image plane using the
    given color.  It doesn't perform
    depth shading which is faster then
    it's counter-part.  It will be
    especially useful for objects
    emmiting light such as distant
    stars, fires, or windows at night.

***************************************)

    Procedure Draw_Gouraud_Panel_3D( Image: Pointer; Var X, Y, Z, Shades; Points: Integer; Color: LongInt );

(*************************************************

  Procedure:  Draw gouraud panel 3-D depth.

    This procedure draws a gouraud shaded color
    panel on the supplied Z-buffered image plane
    using the given color while taking depth
    shading into account.

*************************************************)

    Procedure Draw_Gouraud_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Shades; Points: Integer; Color: LongInt );

(*************************************************

  Procedure:  Draw gouraud colored panel 3-D.

    This procedure draws a gouraud color panel on
    the supplied Z-buffered image plane using the
    given colors while taking depth shading into
    account.

*************************************************)

    Procedure Draw_Gouraud_Color_Panel_3D( Image: Pointer; Var X, Y, Z, Red, Blue, Green; Points: Integer );

(*************************************************

  Procedure:  Draw gouraud colored panel 3-D depth.

    This procedure draws a gouraud color panel on
    the supplied Z-buffered image plane using the
    given colors while taking depth shading into
    account.

*************************************************)

    Procedure Draw_Gouraud_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Red, Blue, Green; Points: Integer );

(***************************************

  Procedure:  Draw texture panel 3-D.

    This procedure draws a texture
    mapped panel on the supplied
    Z-buffered image plane using the
    given texture map.  It doesn't
    perform depth shading and will be
    faster then it's counter-part.  It
    will be especially useful for light
    emmiting objects such as distant
    stars, fires, or windows at night.
    It also can be used for object very
    close to the front for quicker
    rendering.

***************************************)

    Procedure Draw_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, I, J; Points: Integer );

(*************************************************

  Procedure:  Draw textured panel 3-D depth.

    This procedure draws a texture mapped panel on
    the supplied Z-buffered image plane using the
    given texture map while taking depth shading
    into account.  The further away the object is,
    the more it will blend into the Shade_Table's
    far color.

*************************************************)

    Procedure Draw_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, I, J; Points: Integer );

(*************************************************

  Procedure:  Draw shaded textured panel 3-D.

    This procedure draws a shaded texture mapped
    panel on the Z-buffered image plane using the
    given texture map.

*************************************************)

    Procedure Draw_Shaded_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J; Points: Integer );

(*************************************************

  Procedure:  Draw shaded textured panel 3-D depth.

    This procedure draws a shaded texture mapped
    panel on the Z-buffered image plane using the
    given texture map also taking the depth into
    consideration for shading.

*************************************************)

    Procedure Draw_Shaded_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J; Points: Integer );

(*************************************************

  Procedure:  Draw colored texture panel 3-D.

    This procedure draws a colored texture mapped
    panel on the Z-buffered image plane using the
    supplid texture map.

*************************************************)

    Procedure Draw_Colored_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Red, Blue, Green, I, J; Points: Integer );

(*************************************************

  Procedure:  Draw colored texture panel 3-D depth.

    This procedure draws a colored texture mapped
    panel on the Z-buffered image plane using the
    supplid texture map and taking depth into
    consideration for shading.

*************************************************)

    Procedure Draw_Colored_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z,
                                                   Red, Blue, Green, I, J; Points: Integer );

{----------------------------------------------------------------------------}

  Implementation

   { This switch generates additional tracing code for debugging purposes }
    {$UnDef Trace}
    {$Define noTrace}

   { This switch determines if a seperate thread is used for drawing the panels }
    {$UnDef UsingThreads}
    {$Define UsingThreads}

   { This switch generates additional tracing code in the seperate threads }
    {$UnDef ThreadTrace}
    {$Define noThreadTrace}

   { This switch generates additional debugging code }
    {$Define ErrorDialog}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      Images8,
      ImgBase8,
      ImgCore8,
      ImgSprt8,
      MemLock,
      PnlClr8,
      PnlCore,
      PnlTxt8,
      PnlSort,
     {$IfDef Trace}
      Trace,
     {$Else}
     {$IfDef ThreadTrace}
      Trace,
     {$EndIf} {TT}
     {$EndIf} {T}
     {$IfNDef MSDOS}
      Threads,
     {$EndIf}
      Shades8,
      Semaphor;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { This defines the standard stack size }
     {$IfDef CPU64}
      Thread_Stack_Size = 128000;
     {$Else}
      Thread_Stack_Size = 32000;
     {$EndIf}

    Type
     { Defines the colored panel type }
      Colored_Panel_Type = Object( Panel_Draw_Type )
                             XArray,
                             YArray,
                             ZArray: Pass_Integer_Type;
                             Base: ^Color_Panel_Type;
                             Number: Word;
                             Constructor Start( Var My_Result: Integer_Type );
                            {$IfDef FreePascal}
                             Destructor Finish;
                            {$Else}
                             Destructor Finish( Var My_Result: Integer_Type );
                            {$EndIf}
                           End;

      Color_Panel_Block_Type = Object( Colored_Panel_Type )
                                 PColor: Image_Element;
                               End;

      Gouraud_Panel_Block_Type = Object( Color_Panel_Block_Type )
                                   SArray: Pass_Byte_Type;
                                 End;

      Gouraud_Color_Panel_Block_Type = Object( Colored_Panel_Type )
                                         RArray,
                                         BArray,
                                         GArray: Pass_Byte_Type;
                                       End;

      Textured_Panel_Type = Object( Panel_Draw_Type )
                              XArray,
                              YArray,
                              ZArray,
                              IArray,
                              JArray: Pass_Integer_Type;
                              Base: ^Texture_Panel_Type;
                              PanelT: ^Image_Type;
                              Number: Word;
                              Constructor Start( Var My_Result: Integer_Type );
                             {$IfDef FreePascal}
                              Destructor Finish;
                             {$Else}
                              Destructor Finish( Var My_Result: Integer_Type );
                             {$EndIf}
                            End;

      Shaded_Texture_Panel_Type = Object( Textured_Panel_Type )
                                    SArray: Pass_Byte_Type;
                                  End;

      Colored_Texture_Panel_Type = Object( Textured_Panel_Type )
                                     RArray,
                                     BArray,
                                     GArray: Pass_Byte_Type;
                                   End;

      Color_Panel_Pointer_Type = ^Color_Panel_Block_Type;
      Gouraud_Panel_Pointer_Type = ^Gouraud_Panel_Block_Type;
      Gouraud_Color_Panel_Pointer_Type = ^Gouraud_Color_Panel_Block_Type;
      Texture_Panel_Pointer_Type = ^Textured_Panel_Type;
      Shaded_Texture_Panel_Pointer_Type = ^Shaded_Texture_Panel_Type;
      Colored_Texture_Panel_Pointer_Type = ^Colored_Texture_Panel_Type;

    Var
     { This global variable is used for signaling to use the threads or not }
      Use_Threads: Boolean;

     {$IfNDef MSDOS}

     { This holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     { These hold the thread control blocks }
      Color_Panel_Block,
      Color_Panel_Depth_Block: Color_Panel_Pointer_Type;
      Gouraud_Panel_Block,
      Gouraud_Panel_Depth_Block: Gouraud_Panel_Pointer_Type;
      Gouraud_Color_Panel_Block,
      Gouraud_Color_Panel_Depth_Block: Gouraud_Color_Panel_Pointer_Type;
      Texture_Panel_Block,
      Texture_Panel_Depth_Block: Texture_Panel_Pointer_Type;
      Shaded_Texture_Panel_Block,
      Shaded_Texture_Panel_Depth_Block: Shaded_Texture_Panel_Pointer_Type;
      Colored_Texture_Panel_Block,
      Colored_Texture_Panel_Depth_Block: Colored_Texture_Panel_Pointer_Type;

     { These hold the thread handles }
      Color_Panel_Thread_Handle,
      Gouraud_Panel_Thread_Handle,
      Texture_Panel_Thread_Handle,
      Color_Panel_Depth_Thread_Handle,
      Gouraud_Panel_Depth_Thread_Handle,
      Texture_Panel_Depth_Thread_Handle,
      Gouraud_Color_Panel_Thread_Handle,
      Shaded_Texture_Panel_Thread_Handle,
      Colored_Texture_Panel_Thread_Handle,
      Gouraud_Color_Panel_Depth_Thread_Handle,
      Shaded_Texture_Panel_Depth_Thread_Handle,
      Colored_Texture_Panel_Depth_Thread_Handle: Thread_Handle_Type;

     { This holds a semaphore for controlling the threads }
      Continue_Threads: Signal_Semaphore_Type;

     {$EndIf} {MSDOS}

     {$IfDef Trace}
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Colored panel type - Start.

    This method initializes the structure and
    sets the image to nil which signals to the
    system that the block is uninitialized.

*************************************************)

    Constructor Colored_Panel_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Colored_Panel_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the core object }
        Panel_Draw_Type.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Panel_Draw_Type.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Panel_Draw_Type.Start error', My_Result );
             {$EndIf}
            End;
       { Set the object variables }
        Number := 0;
        Base := Nil;
        FillChar( XArray, SizeOf( XArray ), #0 );
        FillChar( YArray, SizeOf( YArray ), #0 );
        FillChar( ZArray, SizeOf( ZArray ), #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Colored panel type - Finish.

    This method un-initializes the structure and
    sets the image to nil which signals to the
    system that the block is uninitialized.

*************************************************)

    Destructor Colored_Panel_Type.Finish;
      Const
        Title = 'Colored_Panel_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish the core object }
       {$IfDef FreePascal}
        Panel_Draw_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        Panel_Draw_Type.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Panel_Draw_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Panel_Draw_Type.Finish error', My_Result );
             {$EndIf}
            End;
       { Reset the variables }
        Number := 0;
        Base := Nil;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Textured panel type - Start.

    This method initializes the structure and
    sets the image to nil which signals to the
    system that the block is uninitialized.

*************************************************)

    Constructor Textured_Panel_Type.Start( Var My_Result: Integer_Type );
      Const
        Title = 'Textured_Panel_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set the core object }
        Panel_Draw_Type.Start( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Panel_Draw_Type.Start error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Panel_Draw_Type.Start error', My_Result );
             {$EndIf}
            End;
       { Set the object variables }
        Number := 0;
        Base := Nil;
        PanelT := Nil;
        FillChar( XArray, SizeOf( XArray ), #0 );
        FillChar( YArray, SizeOf( YArray ), #0 );
        FillChar( ZArray, SizeOf( ZArray ), #0 );
        FillChar( IArray, SizeOf( IArray ), #0 );
        FillChar( JArray, SizeOf( JArray ), #0 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Textured panel type - Finish.

    This method un-initializes the structure and
    sets the image to nil which signals to the
    system that the block is uninitialized.

*************************************************)

    Destructor Textured_Panel_Type.Finish;
      Const
        Title = 'Textured_Panel_Type.Finish';
     {$IfDef FreePascal}
      Var
        My_Result: Integer_Type;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Finish  the core object }
       {$IfDef FreePascal}
        Panel_Draw_Type.Finish;
        My_Result := Get_Error_Code;
       {$Else}
        Panel_Draw_Type.Finish( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Panel_Draw_Type.Finish error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Panel_Draw_Type.Finish error', My_Result );
             {$EndIf}
            End;
       { Reset object variables }
        Number := 0;
        Base := Nil;
        PanelT := Nil;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Generate shade table.

    As previously defined.

***************************************)

    Procedure Generate_Shade_Table( Far_Color: LongInt );
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Generate_Shade_Table starting' );
       {$EndIf}
       { Generate the shade table }
        Internal_Generate_Shade_Table( Far_Color );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Generate_Shade_Table finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw color outline 3-D.

    As previously defined.

***************************************)

    Procedure Draw_Color_Outline_3D( Image: Pointer; Var X, Y, Z; Points, Color: LongInt );
      Const
        Title = 'Draw_Color_Outline_3D';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Valid_3D_Image( Image ) and ( Color <> Clear ) and ( Points < Max_Points )
          then
            With Color_Panel_Type( Image^ ) do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the outline }
                Internal_Draw_Color_Outline( X_Array, Y_Array, Z_Array, Points, Color );
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw color panel 3-D.

    As previously defined.

***************************************)

    Procedure Draw_Color_Panel_3D( Image: Pointer; Var X, Y, Z; Points, Color: LongInt );
      Const
        Title = 'Draw_Color_Panel_3D';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check for valid image }
        If not Valid_3D_Image( Image ) or ( Color = Clear ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort panel elements }
        Sort_Elements1( X_Array, Y_Array, Z_Array, Points );
       {$IfNDef MSDOS}
        If ( Color_Panel_Block <> Nil ) and Use_Threads
          then
            With Color_Panel_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set things up }
                Base := Image;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                Number := Points;
                PColor := Color;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {DOS}
            With Color_Panel_Type( Image^ ) do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Color_Panel( X_Array, Y_Array, Z_Array, Points, Color );
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw color panel 3-D depth.

    As previously defined.

***************************************)

    Procedure Draw_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z; Points, Color: LongInt );
      Const
        Title = 'Draw_Color_Panel_3D_Depth';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not Valid_3D_Image( Image ) or ( Color = Clear ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the elements }
        Sort_Elements1( X_Array, Y_Array, Z_Array, Points );
       {$IfNDef MSDOS}
        If ( Color_Panel_Depth_Block <> Nil ) and Use_Threads
          then
            With Color_Panel_Depth_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                Number := Points;
                PColor := Color;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Color_Panel_Type( Image^ ) do
              Begin
               { Lock the image }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Color_Panel_Depth( X_Array, Y_Array, Z_Array, Points, Color );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw Gouraud panel 3-D.

    As previously defined.

***************************************)

    Procedure Draw_Gouraud_Panel_3D( Image: Pointer; Var X, Y, Z, Shades; Points: Integer; Color: LongInt );
      Const
        Title = 'Draw_Gouraud_Panel_3D';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        S_Array: Pass_Byte_Type absolute Shades;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not Valid_3D_Image( Image ) or ( Color = Clear ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the elements }
        Sort_Elements2( X_Array, Y_Array, Z_Array, S_Array, Points );
       {$IfNDef MSDOS}
        If ( Gouraud_Panel_Block <> Nil ) and Use_Threads
          then
            With Gouraud_Panel_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                SArray := S_Array;
                Number := Points;
                PColor := Color;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Color_Panel_Type( Image^ ) do
              Begin
               { Lock the image }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Gouraud_Panel( X_Array, Y_Array, Z_Array, S_Array, Points, Color );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Procedure:  Draw Gouraud shaded panel 3-D with depth.

    As previously defined.

***********************************************************)

    Procedure Draw_Gouraud_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Shades; Points: Integer; Color: LongInt );
      Const
        Title = 'Draw_Gouraud_Panel_3D_Depth';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        S_Array: Pass_Byte_Type absolute Shades;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not Valid_3D_Image( Image ) or ( Color = Clear ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the panel elements }
        Sort_Elements2( X_Array, Y_Array, Z_Array, S_Array, Points );
       {$IfNDef MSDOS}
        If ( Gouraud_Panel_Depth_Block <> Nil ) and Use_Threads
          then
            With Gouraud_Panel_Depth_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                SArray := S_Array;
                Number := Points;
                PColor := Color;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Color_Panel_Type( Image^ ) do
              Begin
               { Lock the image }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Gouraud_Panel_Depth( X_Array, Y_Array, Z_Array, S_Array, Points, Color );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw Gouraud colored panel 3-D.

    As previously defined.

*************************************************)

    Procedure Draw_Gouraud_Color_Panel_3D( Image: Pointer; Var X, Y, Z, Red, Blue, Green; Points: Integer );
      Const
        Title = 'Draw_Gouraud_Color_Panel_3D';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not Valid_3D_Image( Image ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the panel elements }
        Sort_Elements3( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
       {$IfNDef MSDOS}
        If ( Gouraud_Color_Panel_Block <> Nil ) and Use_Threads
          then
            With Gouraud_Color_Panel_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                RArray := R_Array;
                BArray := B_Array;
                GArray := G_Array;
                Number := Points;
               { Release the structure }
                My_Result  := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Color_Panel_Type( Image^ ) do
              Begin
               { Lock the image }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Gouraud_Color_Panel( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***********************************************************

  Procedure:  Draw Gouraud colored panel 3-D with depth.

    As previously defined.

***********************************************************)

    Procedure Draw_Gouraud_Color_Panel_3D_Depth( Image: Pointer; Var X, Y, Z, Red, Blue, Green; Points: Integer );
      Const
        Title = 'Draw_Gouraud_Color_Panel_3D_Depth';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not Valid_3D_Image( Image ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the panel elements }
        Sort_Elements3( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
       {$IfNDef MSDOS}
        If ( Gouraud_Color_Panel_Depth_Block <> Nil ) and Use_Threads
          then
            With Gouraud_Color_Panel_Depth_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                RArray := R_Array;
                BArray := B_Array;
                GArray := G_Array;
                Number := Points;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Color_Panel_Type( Image^ ) do
              Begin
               { Lock the image }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Gouraud_Color_Panel_Depth( X_Array, Y_Array, Z_Array, R_Array, B_Array, G_Array, Points );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Draw texture panel 3-D.

    As previously defined.

***************************************)

    Procedure Draw_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, I, J; Points: Integer );
      Const
        Title = 'Draw_Texture_Panel_3D';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not ( Valid_3D_Image( Image ) and Valid_Image( Texture ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the panel elements }
        Sort_Elements4( X_Array, Y_Array, Z_Array, I_Array, J_Array, Points );
       {$IfNDef MSDOS}
        If ( Texture_Panel_Block <> Nil ) and Use_Threads
          then
            With Texture_Panel_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                PanelT := Texture;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                IArray := I_Array;
                JArray := J_Array;
                Number := Points;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Texture_Panel_Type( Image^ ) do
              Begin
               { Lock the image }
                My_Result := Reserve_With_Fast( Image_Type( Texture^ ) );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Texture_Panel( Image_Type( Texture^ ), X_Array, Y_Array, Z_Array, I_Array, J_Array, Points );
               { Release the image }
                My_Result := Image_Type( Texture^ ).Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Image_Type( Texture^ ).Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw texture panel 3-D depth.

    As previously defined.

*************************************************)

    Procedure Draw_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, I, J; Points: Integer );
      Const
        Title = 'Draw_Texture_Panel_3D_Depth';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not ( Valid_3D_Image( Image ) and Valid_Image( Texture ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the image elements }
        Sort_Elements4( X_Array, Y_Array, Z_Array, I_Array, J_Array, Points );
       {$IfNDef MSDOS}
        If ( Texture_Panel_Depth_Block <> Nil ) and Use_Threads
          then
            With Texture_Panel_Depth_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                PanelT := Texture;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                IArray := I_Array;
                JArray := J_Array;
                Number := Points;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Texture_Panel_Type( Image^ ) do
              Begin
               { Lock the image & panel texture }
                My_Result := Reserve_With_Fast( Image_Type( Texture^ ) );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Texture_Panel_Depth( Image_Type( Texture^ ), X_Array, Y_Array,
                                                   Z_Array, I_Array, J_Array, Points );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Release the texture }
                My_Result := Image_Type( Texture^ ).Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Image_Type( Texture^ ).Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw shaded texture panel 3-D.

    As previously defined.

*************************************************)

    Procedure Draw_Shaded_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J; Points: Integer );
      Const
        Title = 'Draw_Shaded_Texture_Panel_3D';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        S_Array: Pass_Byte_Type absolute Shades;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not ( Valid_3D_Image( Image ) and Valid_Image( Texture ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the panel elements }
        Sort_Elements5( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, Points );
       {$IfNDef MSDOS}
        If ( Shaded_Texture_Panel_Block <> Nil ) and Use_Threads
          then
            With Shaded_Texture_Panel_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                PanelT := Texture;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                IArray := I_Array;
                JArray := J_Array;
                SArray := S_Array;
                Number := Points;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Texture_Panel_Type( Image^ ) do
              Begin
               { Lock the image & Texture }
                My_Result := Reserve_With_Fast( Image_Type( Texture^ ) );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Shaded_Texture_Panel( Image_Type( Texture^ ), X_Array, Y_Array,
                                                    Z_Array, I_Array, J_Array, S_Array, Points );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Release the texture }
                My_Result := Image_Type( Texture^ ).Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Image_Type( Texture^ ).Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw shaded texture panel 3-D depth.

    As previously defined.

*************************************************)

    Procedure Draw_Shaded_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z, Shades, I, J; Points: Integer );
      Const
        Title = 'Draw_Shaded_Texture_Panel_3D_Depth';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        S_Array: Pass_Byte_Type absolute Shades;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not ( Valid_3D_Image( Image ) and Valid_Image( Texture ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the panel elements }
        Sort_Elements5( X_Array, Y_Array, Z_Array, I_Array, J_Array, S_Array, Points );
       {$IfNDef MSDOS}
        If ( Shaded_Texture_Panel_Depth_Block <> Nil ) and Use_Threads
          then
            With Shaded_Texture_Panel_Depth_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                PanelT := Texture;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                IArray := I_Array;
                JArray := J_Array;
                SArray := S_Array;
                Number := Points;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Texture_Panel_Type( Image^ ) do
              Begin
               { Lock the image and texture }
                My_Result := Reserve_With_Fast( Image_Type( Texture^ ) );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Shaded_Texture_Panel_Depth( Image_Type( Texture^ ), X_Array, Y_Array,
                                                          Z_Array, I_Array, J_Array, S_Array, Points );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Release the texture }
                My_Result := Image_Type( Texture^ ).Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Image_Type( Texture^ ).Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw colored texture panel 3-D.

    As previously defined.

*************************************************)

    Procedure Draw_Colored_Texture_Panel_3D( Image, Texture: Pointer; Var X, Y, Z, Red, Blue, Green, I, J; Points: Integer );
      Const
        Title = 'Draw_Colored_Texture_Panel_3D';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not ( Valid_3D_Image( Image ) and Valid_Image( Texture ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the panel elements }
        Sort_Elements6( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, Points );
       {$IfNDef MSDOS}
        If ( Colored_Texture_Panel_Block <> Nil ) and Use_Threads
          then
            With Colored_Texture_Panel_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                PanelT := Texture;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                IArray := I_Array;
                JArray := J_Array;
                RArray := R_Array;
                BArray := B_Array;
                GArray := G_Array;
                Number := Points;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Texture_Panel_Type( Image^ ) do
              Begin
               { Lock the image and texture }
                My_Result := Reserve_With_Fast( Image_Type( Texture^ ) );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Colored_Texture_Panel( Image_Type( Texture^ ), X_Array, Y_Array, Z_Array,
                                                     I_Array, J_Array, R_Array, B_Array, G_Array, Points );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Release the texture }
                My_Result := Image_Type( Texture^ ).Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Image_Type( Texture^ ).Release_Fast error',
                                   My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Draw colored texture panel 3-D depth.

    As previously defined.

*************************************************)

    Procedure Draw_Colored_Texture_Panel_3D_Depth( Image, Texture: Pointer; Var X, Y, Z,
                                                   Red, Blue, Green, I, J; Points: Integer );
      Const
        Title = 'Draw_Colored_Texture_Panel_3D_Depth';
      Var
        X_Array: Pass_Integer_Type absolute X;
        Y_Array: Pass_Integer_Type absolute Y;
        Z_Array: Pass_Integer_Type absolute Z;
        I_Array: Pass_Integer_Type absolute I;
        J_Array: Pass_Integer_Type absolute J;
        R_Array: Pass_Byte_Type absolute Red;
        B_Array: Pass_Byte_Type absolute Blue;
        G_Array: Pass_Byte_Type absolute Green;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If not ( Valid_3D_Image( Image ) and Valid_Image( Texture ) ) or ( Points < 3 ) or ( Points > Max_Points )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting' );
             {$EndIf}
              Exit;
            End;
       { Sort the image elements }
        Sort_Elements6( X_Array, Y_Array, Z_Array, I_Array, J_Array, R_Array, B_Array, G_Array, Points );
       {$IfNDef MSDOS}
        If ( Colored_Texture_Panel_Depth_Block <> Nil ) and Use_Threads
          then
            With Colored_Texture_Panel_Depth_Block^ do
              Begin
               { Lock the structure }
                My_Result := Reserve_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Set the parameters }
                Base := Image;
                PanelT := Texture;
                XArray := X_Array;
                YArray := Y_Array;
                ZArray := Z_Array;
                IArray := I_Array;
                JArray := J_Array;
                RArray := R_Array;
                BArray := B_Array;
                GArray := G_Array;
                Number := Points;
               { Release the structure }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Start the thread operation }
                Do_Thread;
              End
          else
       {$EndIf} {MSDOS}
            With Texture_Panel_Type( Image^ ) do
              Begin
               { Lock the image & Texture }
                My_Result := Reserve_With_Fast( Image_Type( Texture^ ) );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Reserve_With_Fast error', My_Result );
                     {$EndIf}
                      Exit;
                    End;
               { Draw the panel }
                Internal_Draw_Colored_Texture_Panel_Depth( Image_Type( Texture^ ), X_Array, Y_Array, Z_Array,
                                                           I_Array, J_Array, R_Array, B_Array, G_Array, Points );
               { Release the image }
                My_Result := Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Release_Fast error', My_Result );
                     {$EndIf}
                    End;
               { Release the texture }
                My_Result := Image_Type( Texture^ ).Release_Fast;
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ': Image_Type( Texture^ ).Release_Fast error', My_Result );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                     {$EndIf}
                    End;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfNDef MSDOS}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Color panel thread.

    This function runs in the background
    waiting for instructions to start
    drawing the color panel.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Color_Panel_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Color_Panel_Thread';
      Var
        Block: Color_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'ColorPanelThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'CPT8.Txt', Title + ' starting' );
       {$EndIf}
       { Check for valid parameter }
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Color_Panel_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
           { Wait for the signal }
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                   { Lock the structure }
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Color_Panel_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base )
                      then
                        Begin
                         { Lock the image }
                          My_Result := Base^.Reserve_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Color_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                         { Perform the operation }
                          Base^.Internal_Draw_Color_Panel( XArray, YArray, ZArray, Number, PColor );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Color_Panel finished' );
                         {$EndIf}
                         { Release the image }
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Color_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                          My_Result := Invalid_Pointer;
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                        End;
                    Base := Nil;
                   { Release the structure }
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Color_Panel_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Color panel depth thread.

    This function runs in the background
    waiting for instructions to start
    drawing the color panel with depth
    shadeing.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Color_Panel_Depth_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Color_Panel_Depth_Thread';
      Var
        Block: Color_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'ColorPanelDepthThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'CPDT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Color_Panel_Depth_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Color_Panel_Depth_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base )
                      then
                        Begin
                          My_Result := Base^.Reserve_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Color_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Color_Panel_Depth( XArray, YArray, ZArray, Number, PColor );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Color_Panel_Depth finished' );
                         {$EndIf}
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Color_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                          My_Result := Invalid_Pointer;
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                        End;
                    Base := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                 End;
          End;
       { Set the return code }
        Color_Panel_Depth_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud panel thread.

    This function runs in the background
    waiting for instructions to start
    drawing the gouraud shaded color
    panel.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Gouraud_Panel_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Gouraud_Panel_Thread';
      Var
        Block: Gouraud_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'GouraudPanelThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'GPT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ':Block error' );
             {$EndIf}
              Gouraud_Panel_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title +
                               ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                  Gouraud_Panel_Thread := My_Result;
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                  Exit;
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Gouraud_Panel_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title +
                                       ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base )
                      then
                        Begin
                          My_Result := Base^.Reserve_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Gouraud_Panel( XArray, YArray, ZArray, SArray, Number, PColor );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Gouraud_Panel finished' );
                         {$EndIf}
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                          My_Result := Invalid_Pointer;
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                        End;
                    Base := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                 End;
          End;
       { Set the return code }
        Gouraud_Panel_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud panel depth thread.

    This function runs in the background
    waiting for instructions to start
    drawing the gouraud shaded color
    panel with depth shading.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function Gouraud_Panel_Depth_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Gouraud_Panel_Depth_Thread';
      Var
        Block: Gouraud_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'GouraudPanelDepthThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'GPDT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLnInt( My_Trace_File, Title + ': Block error', My_Result );
             {$EndIf}
              Gouraud_Panel_Depth_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title +
                              ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Gouraud_Panel_Depth_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base )
                      then
                        Begin
                          My_Result := Base^.Reserve_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Gouraud_Panel_Depth( XArray, YArray, ZArray, SArray, Number, PColor );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Gouraud_Panel_Depth finished' );
                         {$EndIf}
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Gouraud_Panel_Depth_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Gouraud color panel thread.

    This function runs in the background
    waiting for instructions to start
    drawing the gouraud color shaded
    panel.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Gouraud_Color_Panel_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Gouraud_Color_Panel_Thread';
      Var
        Block: Gouraud_Color_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'GouraudColorPanelThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'GCPT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Gouraud_Color_Panel_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Gouraud_Color_Panel_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base )
                      then
                        Begin
                          My_Result := Base^.Reserve_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Color_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Gouraud_Color_Panel( XArray, YArray, ZArray, RArray, BArray, GArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Gouraud_Color_Panel finished' );
                         {$EndIf}
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Color_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Gouraud_Color_Panel_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Gouraud color panel depth thread.

    This function runs in the background waiting
    for instructions to start drawing the gouraud
    color shaded panel with depth shading.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Gouraud_Color_Panel_Depth_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Gouraud_Color_Panel_Depth_Thread';
      Var
        Block: Gouraud_Color_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'GouraudColorPanelDepthThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'GCPDT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Gouraud_Color_Panel_Depth_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Gouraud_Color_Panel_Depth_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base )
                      then
                        Begin
                          My_Result := Base^.Reserve_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Color_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Gouraud_Color_Panel_Depth( XArray, YArray, ZArray,
                                                                         RArray, BArray, GArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Gouraud_Color_Panel_Depth finished' );
                         {$EndIf}
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ':Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Gouraud_Color_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Gouraud_Color_Panel_Depth_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Texture panel thread.

    This function runs in the background
    waiting for instructions to start
    drawing the texture mapped panel. It
    returns zero if sucessful, otherwise
    an error code.

***************************************)

    Function Texture_Panel_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Texture_Panel_Thread';
      Var
        Block: Texture_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'TexturePanelThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'TPT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Texture_Panel_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Texture_Panel_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result = 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIF}
                        End;
                    If Valid_3D_Image( Base ) and Valid_Image( PanelT )
                      then
                        Begin
                          My_Result := Base^.Reserve_With_Fast( PanelT^ );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Texture_Panel( PanelT^, XArray, YArray, ZArray, IArray, JArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Texture_Panel finished' );
                         {$EndIf}
                          My_Result := PanelT^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ':Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    PanelT := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Texture_Panel_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Texture panel depth thread.

    This function runs in the background
    waiting for instructions to start
    drawing the texture mapped panel
    with depth shading. It returns zero
   if successful, otherwise an error
   code.

***************************************)

    Function Texture_Panel_Depth_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Texture_Panel_Depth_Thread';
      Var
        Block: Texture_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'TexturePanelDepthThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'TPDT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Texture_Panel_Depth_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Texture_Panel_Depth_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base ) and Valid_Image( PanelT )
                      then
                        Begin
                          My_Result := Base^.Reserve_With_Fast( PanelT^ );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Texture_Panel_Depth( PanelT^, XArray, YArray,
                                                                   ZArray, IArray, JArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Texture_Panel_Depth finished' );
                         {$EndIf}
                          My_Result := PanelT^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    PanelT := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Texture_Panel_Depth_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Shaded texture panel thread.

    This function runs in the background waiting
    for instructions to start drawing the shaded
    texture mapped panel.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Shaded_Texture_Panel_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Shaded_Texture_Panel_Thread';
      Var
        Block: Shaded_Texture_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'ShadedTexturePanelThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'STPT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLnInt( My_Trace_File, Title + ': Block error', My_Result );
             {$EndIf}
              Shaded_Texture_Panel_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Shaded_Texture_Panel_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base ) and Valid_Image( PanelT )
                      then
                        Begin
                          My_Result := Base^.Reserve_With_Fast( PanelT^ );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Shaded_Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Shaded_Texture_Panel( PanelT^, XArray, YArray, ZArray,
                                                                    IArray, JArray, SArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Shaded_Texture_Panel finished' );
                         {$EndIf}
                          My_Result := PanelT^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Shaded_Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ':Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Shaded_Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    PanelT := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Shaded_Texture_Panel_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Shaded texture panel depth thread.

    This function runs in the background waiting
    for instructions to start drawing the shaded
    texture mapped panel with depth shadeing.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Shaded_Texture_Panel_Depth_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Shaded_Texture_Panel_Depth_Thread';
      Var
        Block: Shaded_Texture_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'ShadedTexturePanelDepthThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'STPDT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Shaded_Texture_Panel_Depth_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Shaded_Texture_Panel_Depth_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base ) and Valid_Image( PanelT )
                      then
                        Begin
                          My_Result := Base^.Reserve_With_Fast( PanelT^ );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Shaded_Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Shaded_Texture_Panel_Depth( PanelT^, XArray, YArray, ZArray,
                                                                          IArray, JArray, SArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Shaded_Texture_Panel_Depth finished' );
                         {$EndIf}
                          My_Result := PanelT^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Shaded_Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Shaded_Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    PanelT := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Shaded_Texture_Panel_Depth_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Colored texture panel thread.

    This function runs in the background waiting
    for instructions to start drawing the Georaud
    color shaded texture mapped panel.  It returns
    zero if successful, otherwise an error code.

*************************************************)

    Function Colored_Texture_Panel_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Colored_Texture_Panel_Thread';
      Var
        Block: Colored_Texture_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'ColoredTexturePanelThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'CTPT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Colored_Texture_Panel_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Colored_Texture_Panel_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base ) and Valid_Image( PanelT )
                      then
                        Begin
                          My_Result := Base^.Reserve_With_Fast( PanelT^ );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Colored_Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Colored_Texture_Panel( PanelT^, XArray, YArray, ZArray, IArray,
                                                                     JArray, RArray, BArray, GArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Colored_Texture_Panel finished' );
                         {$EndIf}
                          My_Result := PanelT^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Colored_Texture_Panel_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    PanelT := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Colored_Texture_Panel_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Colored texture panel depth thread.

    This function runs in the background waiting
    for instructions to start drawing the Georaud
    color shaded texture mapped panel with depth
    shading.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function Colored_Texture_Panel_Depth_Thread( Point: Pointer ): LongInt; Far;
      Const
        Title = 'Colored_Texture_Panel_Depth_Thread';
      Var
        Block: Colored_Texture_Panel_Pointer_Type absolute Point;
        My_Result: LongInt;
       {$IfDef ThreadTrace}
        My_Trace_File: Trace_File_Type;
       {$EndIf}
      Begin
        My_Result := Register_Thread_Name( 'ColoredTexturePanelDepthThread' );
       {$IfDef ThreadTrace}
        TSetup( My_Trace_File, 'CTPDT8.Txt', Title + ' starting' );
       {$EndIf}
        If Block = Nil
          then
            Begin
              My_Result := Invalid_Pointer;
             {$IfDef ThreadTrace}
              TWriteLn( My_Trace_File, Title + ': Block error' );
             {$EndIf}
              Colored_Texture_Panel_Depth_Thread := My_Result;
             {$IfDef ErrorDialog}
              Error_Dialog( 'Panels8.' + Title + ': Block error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Check_Signal_Semaphore( Continue_Threads );
        While My_Result = 0 do
          Begin
            My_Result := Wait_Signal_Semaphore( Block^.Draw_Start );
            If My_Result <> 0
              then
                Begin
                 {$IfDef ThreadTrace}
                  TWriteLnInt( My_Trace_File, Title + ': Wait_Signal_Semaphore( Draw_Start ) error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'Panels8.' + Title + ': Wait_Signal_Semaphore error', My_Result );
                 {$EndIf}
                End
              else
                My_Result := Check_Signal_Semaphore( Continue_Threads );
            If My_Result = 0
              then
                With Block^ do
                  Begin
                    My_Result := Reserve_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Colored_Texture_Panel_Depth_Thread := My_Result;
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Reserve_Fast error', My_Result );
                         {$EndIf}
                          Exit;
                        End;
                   {$IfDef ThreadTrace}
                    TWriteLn( My_Trace_File, Title + ': Thread awakening' );
                   {$EndIf}
                    My_Result := Reset_Signal_Semaphore( Draw_Start );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Reset_Signal_Semaphore( Draw_Start ) error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Reset_Signal_Semaphore error', My_Result );
                         {$EndIf}
                        End;
                    If Valid_3D_Image( Base ) and Valid_Image( PanelT )
                      then
                        Begin
                          My_Result := Base^.Reserve_With_Fast( PanelT^ );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Colored_Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Reserve_With_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Post_Signal_Semaphore( Draw_Finish );
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title +
                                             ': Post_Signal_Semaphore( Draw_Finish ) error', My_Result );
                               {$EndIf}
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Post_Signal_Semaphore error', My_Result );
                               {$EndIf}
                              End;
                          Base^.Internal_Draw_Colored_Texture_Panel_Depth( PanelT^, XArray, YArray, ZArray, IArray,
                                                                           JArray, RArray, BArray, GArray, Number );
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Internal_Draw_Colored_Texture_Panel_Depth finished' );
                         {$EndIf}
                          My_Result := PanelT^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Colored_Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Texture^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                          My_Result := Base^.Release_Fast;
                          If My_Result <> 0
                            then
                              Begin
                               {$IfDef ThreadTrace}
                                TWriteLnInt( My_Trace_File, Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Colored_Texture_Panel_Depth_Thread := My_Result;
                               {$IfDef ErrorDialog}
                                Error_Dialog( 'Panels8.' + Title + ': Base^.Release_Fast error', My_Result );
                               {$EndIf}
                                Exit;
                              End;
                        End
                      else
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLn( My_Trace_File, Title + ': Invalid Image error' );
                         {$EndIf}
                          My_Result := Invalid_Pointer;
                        End;
                    Base := Nil;
                    PanelT := Nil;
                    My_Result := Release_Fast;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef ThreadTrace}
                          TWriteLnInt( My_Trace_File, Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                         {$IfDef ErrorDialog}
                          Error_Dialog( 'Panels8.' + Title + ': Block.Release_Fast error', My_Result );
                         {$EndIf}
                        End;
                  End;
          End;
       { Set the return code }
        Colored_Texture_Panel_Depth_Thread := My_Result;
       {$IfDef ThreadTrace}
        TDoneInt( My_Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Exit procedure.

    This procedure cleans up the memory
    allocation and stops the unit
    threads.

***************************************)

    Procedure Exit_Procedure; Far;
      Const
        Title = 'Exit_Procedure';

     (* This sub-procedure handles some of the thread communications *)
      Procedure Process_Color_Thread( Hold: Color_Panel_Pointer_Type; Thread_Handle: Thread_Handle_Type );
        Const
          Title = 'Exit_Procedure.Process_Color_Thread';
        Var
          Thread_Result: LongInt;
          My_Result: Integer_Type;
        Begin
         { Signal the thread to start }
          My_Result := Post_Signal_Semaphore( Hold^.Draw_Start );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Sempahore( Hold^.Draw_Start ) error', My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
               {$EndIf}
              End;
         { Wait for the thread to end }
          My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Wait_Thread_Done( Thread_Handle ) error', My_Result );
               {$EndIf}
              End;
        { In case our threads generated a run-time error, release the structures to prevent tie-ups }
          My_Result := Hold^.Release_Fast;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Hold^.Release_Fast error', My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
               {$EndIf}
              End;
         { Finish the structure }
         {$IfDef FreePascal}
          Hold^.Finish;
          My_Result := Hold^.Get_Error_Code;
         {$Else}
          Hold^.Finish( My_Result );
         {$EndIf}
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Hold^.Finish error', My_Result );
               {$EndIf}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles some of the thread communications *)
      Procedure Process_Color2_Thread( Hold: Gouraud_Color_Panel_Pointer_Type; Thread_Handle: Thread_Handle_Type );
        Const
          Title = 'Exit_Procedure.Process_Color2_Thread';
        Var
          Thread_Result: LongInt;
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Signal the thread to start }
          My_Result := Post_Signal_Semaphore( Hold^.Draw_Start );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Sempahore( Hold^.Draw_Start ) error', My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
               {$EndIf}
              End;
         { Wait for the thread to end }
          My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Wait_Thread_Done( Thread_Handle ) error', My_Result );
               {$EndIf}
              End;
         { In case our threads generated a run-time error, release the structures to prevent tie-ups }
          My_Result := Hold^.Release_Fast;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Hold^.Release_Fast error', My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
               {$EndIf}
              End;
         { Finish the structure }
         {$IfDef FreePascal}
          Hold^.Finish;
          My_Result := Hold^.Get_Error_Code;
         {$Else}
          Hold^.Finish( My_Result );
         {$EndIf}
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Hold^.Finish error', My_Result );
               {$EndIf}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This sub-procedure handles some of the thread communications *)
      Procedure Process_Texture_Thread( Hold: Texture_Panel_Pointer_Type; Thread_Handle: Thread_Handle_Type );
        Const
          Title = 'Exit_Procedure.Process_Texture_Thread';
        Var
          Thread_Result: LongInt;
          My_Result: Integer_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Signal the thread to start }
          My_Result := Post_Signal_Semaphore( Hold^.Draw_Start );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Post_Signal_Sempahore( Hold^.Draw_Start ) error', My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
               {$EndIf}
              End;
         { Wait for the thread to end }
          My_Result := Wait_Thread_Done( Thread_Handle, Thread_Result );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Wait_Thread_Done( Thread_Handle ) error', My_Result );
               {$EndIf}
              End;
         { In case our threads generated a run-time error, release the structures to prevent tie-ups }
          My_Result := Hold^.Release_Fast;
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Hold^.Release_Fast error', My_Result );
                TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
               {$EndIf}
              End;
         { Finish the structure }
         {$IfDef FreePascal}
          Hold^.Finish;
          My_Result := Hold^.Get_Error_Code;
         {$Else}
          Hold^.Finish( My_Result );
         {$EndIf}
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ': Hold^.Finish error', My_Result );
               {$EndIf}
              End;
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Var
        Hold1: Color_Panel_Pointer_Type;
        Hold2: Gouraud_Panel_Pointer_Type;
        Hold3: Gouraud_Color_Panel_Pointer_Type;
        Hold4: Texture_Panel_Pointer_Type;
        Hold5: Shaded_Texture_Panel_Pointer_Type;
        Hold6: Colored_Texture_Panel_Pointer_Type;
        My_Result: Integer_Type;
      Begin
       { Restore the previous exit routine }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'Panels8.' + Title + ' starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { This should prevent any further threads from taking on more work }
        Use_Threads := False;
       { Signal to the threads to stop }
        My_Result := Reset_Signal_Semaphore( Continue_Threads );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Reset_Signal_Semaphore( Continue_Threads ) error', My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
             {$EndIf}
            End;
       { Give time for the threads to complete }
        Delay( 100 );
       { Free up the color panel block memory }
        If Color_Panel_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold1 := Color_Panel_Block;
              Color_Panel_Block := Nil;
              Process_Color_Thread( Hold1, Color_Panel_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold1 );
              Memory_Unlock;
            End;
       { Free up the color panel depth block memory }
        If Color_Panel_Depth_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold1 := Color_Panel_Depth_Block;
              Color_Panel_Depth_Block := Nil;
              Process_Color_Thread( Hold1, Color_Panel_Depth_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold1 );
              Memory_Unlock;
            End;
       { Free up the gouraud panel block memory }
        If Gouraud_Panel_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold2 := Gouraud_Panel_Block;
              Gouraud_Panel_Block := Nil;
              Process_Color_Thread( Hold2, Gouraud_Panel_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold2 );
              Memory_Unlock;
            End;
       { Free up the gouraud panel depth block memory }
        If Gouraud_Panel_Depth_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold2 := Gouraud_Panel_Depth_Block;
              Gouraud_Panel_Depth_Block := Nil;
              Process_Color_Thread( Hold2, Gouraud_Panel_Depth_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold2 );
              Memory_Unlock;
            End;
       { Free up the gouraud color panel block memory }
        If Gouraud_Color_Panel_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold3 := Gouraud_Color_Panel_Block;
              Gouraud_Color_Panel_Block := Nil;
              Process_Color2_Thread( Hold3, Gouraud_Color_Panel_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold3 );
              Memory_Unlock;
            End;
       { Free up the gouraud color depth panel block memory }
        If Gouraud_Color_Panel_Depth_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold3 := Gouraud_Color_Panel_Depth_Block;
              Gouraud_Color_Panel_Depth_Block := Nil;
              Process_Color2_Thread( Hold3, Gouraud_Color_Panel_Depth_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold3 );
              Memory_Unlock;
            End;
       { Free up the textured panel block memory }
        If Texture_Panel_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold4 := Texture_Panel_Block;
              Texture_Panel_Block := Nil;
              Process_Texture_Thread( Hold4, Texture_Panel_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold4 );
              Memory_Unlock;
            End;
       { Free up the textured panel depth block memory }
        If Texture_Panel_Depth_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold4 := Texture_Panel_Depth_Block;
              Texture_Panel_Depth_Block := Nil;
              Process_Texture_Thread( Hold4, Texture_Panel_Depth_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold4 );
              Memory_Unlock;
            End;
       { Free up the shaded texture panel block memory }
        If Shaded_Texture_Panel_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold5 := Shaded_Texture_Panel_Block;
              Shaded_Texture_Panel_Block := Nil;
              Process_Texture_Thread( Hold5, Shaded_Texture_Panel_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold5 );
              Memory_Unlock;
            End;
       { Free up the shaded texture panel depth block memory }
        If Shaded_Texture_Panel_Depth_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold5 := Shaded_Texture_Panel_Depth_Block;
              Shaded_Texture_Panel_Depth_Block := Nil;
              Process_Texture_Thread( Hold5, Shaded_Texture_Panel_Depth_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold5 );
              Memory_Unlock;
            End;
       { Free up the colored texture panel block memory }
        If Colored_Texture_Panel_Block <> Nil
          then
            Begin
             { Capture the pointer }
              Hold6 := Colored_Texture_Panel_Block;
              Colored_Texture_Panel_Block := Nil;
              Process_Texture_Thread( Hold6, Colored_Texture_Panel_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold6 );
              Memory_Unlock;
            End;
       { Free up the colored texture panel depth block memory }
        If Colored_Texture_Panel_Depth_Block <> Nil
          then
            Begin
             { Capture the ointer }
              Hold6 := Colored_Texture_Panel_Depth_Block;
              Colored_Texture_Panel_Depth_Block := Nil;
              Process_Texture_Thread( Hold6, Colored_Texture_Panel_Depth_Thread_Handle );
             { Dispose of the working structure }
              Memory_Lock;
              Dispose( Hold6 );
              Memory_Unlock;
            End;
        My_Result := End_Signal_Semaphore( Continue_Threads );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': End_Signal_Semaphore( Continue_Threads ) error', My_Result );
              TWriteLn( Trace_File, Title + '--- ' + Map_Semaphore_Error( My_Result ) );
             {$EndIf}
            End;
       {$IfDef Trace}
        TDone( Trace_File, Title + ' finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'Panels8.' + Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {MSDOS}
{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Start background panel threads.

    As previously defined.

*************************************************)

  Procedure Start_Background_Panel_Threads;
    Const
      Title = 'Start_Background_Panel_Threads';
    Var
      My_Result: Integer_Type;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, Title + ' starting' );
     {$EndIf}
     {$IfNDef MSDOS}
     { Exit if everything is set up }
      If Color_Panel_Block <> Nil
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, Title + ' exiting, already done' );
           {$EndIf}
            Exit;
          End;
     { Start the main thread control routine }
      My_Result := Start_Signal_Semaphore( Continue_Threads, True );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Start_Signal_Semaphore( Continue_Threads )', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Start_Signal_Semaphore( Continue_Threads )', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt the memory allocation }
      If SizeOf( Color_Panel_Block ) > BlockAvail
        then
          Color_Panel_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Color_Panel_Block );
            Memory_Unlock;
          End;
     { Verify memory allocation }
      If Color_Panel_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Color_Panel_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Color_Panel_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the structure }
      Color_Panel_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Color_Panel_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Color_Panel_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Color_Panel_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Color_Panel_Thread,
                                {$Else}
                                 Color_Panel_Thread,
                                {$EndIf}
                                 Color_Panel_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Color_Panel_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Color_Panel_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt the memory allocation }
      If SizeOf( Color_Panel_Depth_Block ) > BlockAvail
        then
          Color_Panel_Depth_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Color_Panel_Depth_Block );
            Memory_Unlock;
          End;
     { Verify the memory allocation }
      If Color_Panel_Depth_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Color_Panel_Depth_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Color_Panel_Depth_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Color_Panel_Depth_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Color_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Color_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Color_Panel_Depth_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Color_Panel_Depth_Thread,
                                {$Else}
                                 Color_Panel_Depth_Thread,
                                {$EndIf} {FP}
                                 Color_Panel_Depth_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Color_Panel_Depth_Thread ) error',
                         My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Color_Panel_Depth_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt the memory allocation }
      If SizeOf( Gouraud_Panel_Block ) > BlockAvail
        then
          Gouraud_Panel_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Gouraud_Panel_Block );
            Memory_Unlock;
          End;
     { Verify memory allocation }
      If Gouraud_Panel_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Gouraud_Panel_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Panel_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Gouraud_Panel_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Gouraud_Panel_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Panel_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Gouraud_Panel_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Gouraud_Panel_Thread,
                                {$Else}
                                 Gouraud_Panel_Thread,
                                {$EndIf}
                                 Gouraud_Panel_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Gouraud_Panel_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Gouraud_Panel_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt memory allocaiton }
      If SizeOf( Gouraud_Panel_Depth_Block ) > BlockAvail
        then
          Gouraud_Panel_Depth_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Gouraud_Panel_Depth_Block );
            Memory_Unlock;
          End;
     { Verify the allocation }
      If Gouraud_Panel_Depth_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Gouraud_Panel_Depth_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Panel_Depth_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Gouraud_Panel_Depth_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Gouraud_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Gouraud_Panel_Depth_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Gouraud_Panel_Depth_Thread,
                                {$Else}
                                 Gouraud_Panel_Depth_Thread,
                                {$EndIf}
                                 Gouraud_Panel_Depth_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Gouraud_Panel_Depht_Thread ) error',
                      My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Gouraud_Panel_Depth_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt memory block allocation }
      If SizeOf( Gouraud_Color_Panel_Block ) > BlockAvail
        then
          Gouraud_Color_Panel_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Gouraud_Color_Panel_Block );
            Memory_Unlock;
          End;
     { Verify the allocation }
      If Gouraud_Color_Panel_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Gouraud_Color_Panel_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Color_Panel_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Gouraud_Color_Panel_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Gouraud_Color_Panel_Block^.Start error ', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Color_Panel_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Gouraud_Color_Panel_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Gouraud_Color_Panel_Thread,
                                {$Else}
                                 Gouraud_Color_Panel_Thread,
                                {$EndIf}
                                 Gouraud_Color_Panel_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Gouraud_Color_Panel_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Gouraud_Color_Panel_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt memory allocation }
      If SizeOf( Gouraud_Color_Panel_Depth_Block ) > BlockAvail
        then
          Gouraud_Color_Panel_Depth_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Gouraud_Color_Panel_Depth_Block );
            Memory_Unlock;
          End;
     { Verify the allocation }
      If Gouraud_Color_Panel_Depth_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Gouraud_Color_Panel_Depth_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Color_Panel_Depth_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Gouraud_Color_Panel_Depth_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Gouraud_Color_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Gouraud_Color_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Gouraud_Color_Panel_Depth_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Gouraud_Color_Panel_Depth_Thread,
                                {$Else}
                                 Gouraud_Color_Panel_Depth_Thread,
                                {$EndIf}
                                 Gouraud_Color_Panel_Depth_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Gouraud_Color_Panel_Depth_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Gouraud_Color_Panel_Depth_Thread ) error',
                                 My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the texture panel thread }
      If SizeOf( Texture_Panel_Block ) > BlockAvail
        then
          Texture_Panel_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Texture_Panel_Block );
            Memory_Unlock;
          End;
     { Verify the allocation }
      If Texture_Panel_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Texture_Panel_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Texture_Panel_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Texture_Panel_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Texture_Panel_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Texture_Panel_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Texture_Panel_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Texture_Panel_Thread,
                                {$Else}
                                 Texture_Panel_Thread,
                                {$EndIf}
                                 Texture_Panel_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Texture_Panel_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Texture_Panel_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Allocate the block }
      If SizeOf( Texture_Panel_Depth_Block ) > BlockAvail
        then
          Texture_Panel_Depth_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Texture_Panel_Depth_Block );
            Memory_Unlock;
          End;
     { Check allocation }
      If Texture_Panel_Depth_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Texture_Panel_Depth_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Texture_Panel_Depth_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Texture_Panel_Depth_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Texture_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Texture_Panel_Depth_Block.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Texture_Panel_Depth_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Texture_Panel_Depth_Thread,
                                {$Else}
                                 Texture_Panel_Depth_Thread,
                                {$EndIf}
                                 Texture_Panel_Depth_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title +
                      ': Spawn_Thread( Texture_Panel_Depth_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Texture_Panel_Depth_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt block allocation }
      If SizeOf( Shaded_Texture_Panel_Block ) > BlockAvail
        then
          Shaded_Texture_Panel_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Shaded_Texture_Panel_Block );
            Memory_Unlock;
          End;
     { Check the allocation }
      If Shaded_Texture_Panel_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Shaded_Texture_Panel_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Shaded_Texture_Panel_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Shaded_Texture_Panel_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Shaded_Texture_Panel_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Shaded_Texture_Panel_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Shaded_Texture_Panel_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Shaded_Texture_Panel_Thread,
                                {$Else}
                                 Shaded_Texture_Panel_Thread,
                                {$EndIf}
                                 Shaded_Texture_Panel_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Shaded_Texture_Panel_Thread ) error',
                      My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Shaded_Texture_Panel_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt block allocation }
      If SizeOf( Shaded_Texture_Panel_Depth_Block ) > BlockAvail
        then
          Shaded_Texture_Panel_Depth_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Shaded_Texture_Panel_Depth_Block );
            Memory_Unlock;
          End;
     { Check allocation }
      If Shaded_Texture_Panel_Depth_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Shaded_Texture_Panel_Depth_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Shaded_Texture_Panel_Depth_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Shaded_Texture_Panel_Depth_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Shaded_Texture_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Shaded_Texture_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Shaded_Texture_Panel_Depth_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Shaded_Texture_Panel_Depth_Thread,
                                {$Else}
                                 Shaded_Texture_Panel_Depth_Thread,
                                {$EndIf}
                                 Shaded_Texture_Panel_Depth_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Shaded_Texture_Panel_Depth_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Shaded_Texture_Panel_Depth_Thread ) error',
                                 My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt block allocation }
      If SizeOf( Colored_Texture_Panel_Block ) > BlockAvail
        then
          Colored_Texture_Panel_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Colored_Texture_Panel_Block );
            Memory_Unlock;
          End;
     { Check memory allocation }
      If Colored_Texture_Panel_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Colored_Texture_Panel_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Colored_Texture_Panel_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Colored_Texture_Panel_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Colored_Texture_Panel_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Colored_Texture_Panel_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Colored_Texture_Panel_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Colored_Texture_Panel_Thread,
                                {$Else}
                                 Colored_Texture_Panel_Thread,
                                {$EndIf}
                                 Colored_Texture_Panel_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Colored_Texture_Panel_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Colored_Texture_Panel_Thread ) error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Attempt memory allocation }
      If SizeOf( Colored_Texture_Panel_Depth_Block ) > BlockAvail
        then
          Colored_Texture_Panel_Depth_Block := Nil
        else
          Begin
           { Allocate the memory }
            Memory_Lock;
            New( Colored_Texture_Panel_Depth_Block );
            Memory_Unlock;
          End;
     { Check the allocation }
      If Colored_Texture_Panel_Depth_Block = Nil
        then
          Begin
           {$IfDef Trace}
            TDone( Trace_File, Title + ': Colored_Texture_Panel_Depth_Block allocation error' );
           {$EndIf}
            My_Result := Out_Of_Memory;
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Colored_Texture_Panel_Depth_Block allocation error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
      Colored_Texture_Panel_Depth_Block^.Start( My_Result );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Colored_Texture_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Colored_Texture_Panel_Depth_Block^.Start error', My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Start the thread }
      My_Result := Spawn_Thread( Colored_Texture_Panel_Depth_Thread_Handle,
                                {$IfDef FreePascal}
                                 @Colored_Texture_Panel_Depth_Thread,
                                {$Else}
                                 Colored_Texture_Panel_Depth_Thread,
                                {$EndIf}
                                 Colored_Texture_Panel_Depth_Block, Commit_Entire_Stack, Thread_Stack_Size );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TDoneInt( Trace_File, Title + ': Spawn_Thread( Colored_Texture_Panel_Depth_Thread ) error', My_Result );
           {$EndIf}
           {$IfDef ErrorDialog}
            Severe_Error_Dialog( 'Panels8.' + Title + ': Spawn_Thread( Colored_Texture_Panel_Depth_Thread ) error',
                                 My_Result );
           {$EndIf}
            RunError( My_Result );
          End;
     { Set up the exit procedure }
      Old_Exit_Procedure := ExitProc;
      ExitProc := @Exit_Procedure;
     {$EndIf} {MSDOS}
     {$IfDef Trace}
      TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the thread handles.
    Initialize tthe pointer.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'Panels8 starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Panels8.Txt', 'Unit starting' );
   {$EndIf}
   {$IfNDef MSDOS}
   { Initialize the handles }
    Color_Panel_Thread_Handle := Nil;
    Gouraud_Panel_Thread_Handle := Nil;
    Texture_Panel_Thread_Handle := Nil;
    Color_Panel_Depth_Thread_Handle := Nil;
    Gouraud_Panel_Depth_Thread_Handle := Nil;
    Texture_Panel_Depth_Thread_Handle := Nil;
    Gouraud_Color_Panel_Thread_Handle := Nil;
    Shaded_Texture_Panel_Thread_Handle := Nil;
    Colored_Texture_Panel_Thread_Handle := Nil;
    Gouraud_Color_Panel_Depth_Thread_Handle := Nil;
    Shaded_Texture_Panel_Depth_Thread_Handle := Nil;
    Colored_Texture_Panel_Depth_Thread_Handle := Nil;
   { Initialize the block pointers }
    Color_Panel_Block := Nil;
    Gouraud_Panel_Block := Nil;
    Texture_Panel_Block := Nil;
    Color_Panel_Depth_Block := Nil;
    Gouraud_Panel_Depth_Block := Nil;
    Gouraud_Color_Panel_Block := Nil;
    Texture_Panel_Depth_Block := Nil;
    Shaded_Texture_Panel_Block := Nil;
    Colored_Texture_Panel_Block := Nil;
    Gouraud_Color_Panel_Depth_Block := Nil;
    Shaded_Texture_Panel_Depth_Block := Nil;
    Colored_Texture_Panel_Depth_Block := Nil;
   { Initialize the exit procedure pointer }
    Old_Exit_Procedure := Nil;
   {$EndIf} {MSDOS}
   {$IfDef UsingThreads}
    Use_Threads := True;
   {$Else}
    Use_Threads := False;
   {$EndIf}
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'Panels8 started' );
   {$EndIf}
  End.


