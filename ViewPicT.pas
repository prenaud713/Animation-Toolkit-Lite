(*****************************************************************************

  View picture True Color
    Program version 2.01

  Purpose:
    This program is used to test and demonstrate the abilities of the
    PPToolKit animation subsystems.

  Features:
    Performs image viewing facilities with command line parameter.
      Supported image types include...
        BMP1 (OS/2 bitmap) - working.
        BMP2 (Windows bitmap) - working.
        CEL - Working.
        IFF - Working. (animation unsupported)
        IMG - partially working - B/W & 4 color.
        JFIF - partially working - baseline only.
        JPEG - partially working - baseline only.
        MAC - partially working - B/W only.
        PBM - working.
        PCX - working
        PGM - working.
        Pic - not supported anymore.
        PNG - Working.
        PPM - working.
        PSD - partially working.
        SGI - Unfinished.
        TGA - working.
        TIF - partially working - Fax & CCITT unsupported.
      Supported animation types include...
        ANM - working.
        FLC - working.
        FLI - working.
        GIF - working.

  Limitations:
    Needs VESA compatable video subsystem to operate.

  Versions
    1.00 - Original version.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to use Trace unit.
    1.20 - Updated code for Delphi and Windows64.
    2.00 - Updated code for updated unit.
    2.01 - Added timing code for tracing.

  Copyright 2022-2023, 2018-2019, 2015-2016, 2002-2003, 1996-1998, 1992.
    Paul Renaud.

  Dedication:
    To my aunt Aumparo. RIP

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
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

Program View_Picture_TrueColor( Input, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { This switch generates additional tracing code for debugging }
  {$UnDef Trace}
  {$Define Trace}

 { Set up program for GUI }
  {$IfDef VirtualPascal}
   {$Define GUI}
   {&PMType PM}
   {$M 128000}
  {$Else}
   {$IfNDef SpeedPascal}
    {$Define GUI}
    {$AppType GUI}
   {$EndIf} {SP}
  {$EndIf} {FP}

 { Skip the writing for GUI programs. }
  {$IfNDef Linux}
   {$IfDef GUI}
    {$Define SkipWrite}
   {$EndIf} {GUI}
  {$EndIf} {Lnx}

  Uses
    ECodes,
    ErrorBse,
    FileIO,
    ImagesT,
    MiscBase, { for Delphi }
   {$IfDef Trace}
    Time,
    Trace,
   {$EndIf}
    PicReadT,
    PPTCrt,
    PrgrssT;

  Const
    Use_Resolution = Resolution800x600;

 {$IfDef Trace}
  Var
   { Defines the trace file if needed }
    Trace_File: Trace_File_Type;
 {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set graphics mode.

    This function attempts to set the
    graphic mode to the highest possible
    value.  Note that Color value must
    be set to the highest color value at
    the beginning of this function. It
    returns zero if successful, other-
    wise an error code.

***************************************)

  Function Set_Graphic_Mode( Resolution: Byte ): LongInt;
    Var
      Options: LongInt;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Set_Graphic_Mode starting' );
     {$EndIf}
      Options := 0;
     {$IfDef WindowsAll}
      Options := GraphicMode_UseDirectDraw  { or GraphicMode_UseFullScreen };
     {$EndIf}
      Name_Window( 'View Picture TrueColor', 'View Picture Program' );
      Okay := Graphic_Mode( Resolution, Options );
      If Okay
        then
          Set_Graphic_Mode := 0
        else
          Set_Graphic_Mode := 1;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Set_Graphic_Mode finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Display image.

    This function puts the image on the
    screen and allows the user the
    opportunity to move it around so
    that he/she can see more of it.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

  Function Display_Image( Var Data: Pointer; Var Infile: File; Var Frames: Integer; Var Thread: Word ): LongInt;
    Var
      My_Result: LongInt;
      Row,
      Column: Integer;
      Input: Char;
      Done,
      Okay,
      Motion: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display_Image starting' );
     {$EndIf}
      My_Result := 0;
      Row := 0;
      Column := 0;
      Motion := Frames <> 0;
      Done := False;
      Repeat
        Okay := Screen_Set_Image( Data, Column, Row );
        While Motion and Okay and ( My_Result = 0 ) and
             {$IfDef FreePascal}
              ( not KeyPressed() ) do  { Free Pascal bug }
             {$Else}
              ( not KeyPressed ) do
             {$EndIf}
          Begin
            Delay( Image_Speed( Thread ) );
            My_Result := Image_Update( Infile, Data, Frames, Thread );
            Okay := Screen_Set_Image( Data, Column, Row );
          End;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Display_Image: Image_Update error', My_Result );
             {$EndIf}
            End;
        If Okay
          then
            Begin
             {$IfDef FreePascal}
              Input := ReadKey();  { Free Pascal bug }
             {$Else}
              Input := ReadKey;
             {$EndIf}
            End
          else
            Input := 'A';
        If Input = #0
          then
            Begin
             {$IfDef FreePascal}
              Input := ReadKey();  { Free Pascal bug }
             {$Else}
              Input := ReadKey;
             {$EndIf}
              Case Input of
                'M': { Right arrow }
                  Dec( Column, 5 );
                'K': { Left Arrow }
                  Inc( Column, 5 );
                'H': { Up arrow }
                  Inc( Row, 5 );
                'P': { Down arrow }
                  Dec( Row, 5 );
                #71: { Home Key }
                  Begin;
                    Row := 0;
                    Column := 0;
                  End;
                'I': { Page up key }
                  Inc( Row, 150 );
                'Q': { Page down key }
                  Dec( Row, 150 );
              End; {case}
            End;
        Done := Input = #27;
        Screen_Clear;
      Until Done or ( not Okay ) or ( My_Result <> 0 );
      Display_Image := My_Result;
     {$IfDef Trace}
      TWriteLnInt( Trace_File, 'Display_Image finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Display.

    This procedure reads in the image
    and displays it on the screen.

***************************************)

  Procedure Display( Var File_Name: String );
    Var
      Data: Pointer;
     {$IfDef Trace}
      End_Time: Real_Type;
      Start_Time: LongInt;
     {$EndIf}
      My_Result: LongInt;
      Infile: File;
      Frames: Integer;
      Thread: Word;
      Okay: Boolean;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display starting' );
     {$EndIf}
     { Set up the graphic mode. }
      My_Result := Set_Graphic_Mode( Use_Resolution );
      If My_Result <> 0
        then
          Begin
           {$IfDef SkipWrite}
            Error_Dialog( 'Unsupported Graphic Mode ', My_Result );
           {$Else}
            WriteLn( 'Graphic mode unsupported' );
           {$EndIf} {SkipWrite}
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Display exiting, Graphic_Mode error', My_Result );
           {$EndIf}
            Exit;
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display: Starting image read' );
     {$EndIf}
      Screen_Clear;
      Data := Nil;
      Assign( Infile, File_Name );
     { Open the file }
      My_Result := File_Reset( Infile, False );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Display exiting, File error', My_Result );
           {$EndIf}
            Restore_Mode;
           {$IfDef SkipWrite}
            Error_Dialog( 'File error ', My_Result );
           {$Else}
            WriteLn( 'File error ', My_Result );
           {$EndIf} {SkipWrite}
            Exit;
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display: File_Reset( Infile ) successful' );
     {$EndIf}
      My_Result := Thread_SetUp( Thread );
      If My_Result = 0
        then
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Display: Set_Up_For_Thread successful' );
           {$EndIf}
           { Display the progress indicator }
            Start_Progress_Dialog( 'Reading Image...' );
           {$IfDef Trace}
            Start_Time := Start_Timer;
           {$EndIf}
           { Read in the image}
            My_Result := Image_Read( Infile, Data, Frames, Thread, Progress );
           {$IfDef Trace}
            End_Time := End_Timer( Start_Time );
           {$EndIf}
           { Close the progress dialog }
            Wait_Progress_Finished;
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Display: Image_Read result is', My_Result );
            TWriteLnReal( Trace_File, 'Display: Time to read image is', End_Time );
           {$EndIf}
            If Data <> Nil
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'Display: Attempting image display' );
                 {$EndIf}
                  My_Result := Display_Image( Data, Infile, Frames, Thread );
                  Delay( 1000 );
                End;
          End
        else
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Display: Thread_SetUp error', My_Result );
           {$EndIf}
          End;
      Restore_Mode;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display: Restore_Mode finished' );
     {$EndIf}
      My_Result := Thread_Release( Thread );
      If My_Result <> 0
        then
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Display: Thread_Release error', My_Result );
           {$EndIf}
          End;
     { Close the file }
      My_Result := File_Close( Infile );
     { Dispose of the image }
      Image_Dispose( Data );
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get parameters.

    This procedure gets the parameters
    from the command line parameters
    list.

***************************************)

  Procedure Get_Parameters( Var File_Name: String );
    Var
      Data: String;
      Counter: Byte;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Get_Parameters starting' );
     {$EndIf}
      File_Name := '';
      Counter := 0;
      While Counter < ParamCount do
        Begin
          Inc( Counter );
          Data := ParamStr( Counter );
          If Data[ 1 ] in [ #39, '"' ]
            then
              Begin
                If Data[ 1 ] <> Data[ Length( Data ) ]
                  then
                    Repeat
                      Inc( Counter );
                      Data := Data + ' ' + ParamStr( Counter );
                    Until ( Counter >= ParamCount ) or ( Data[ 1 ] = Data[ Length( Data ) ] );
                If Data[ 1 ] = Data[ Length( Data ) ]
                  then
                    Delete( Data, Length( Data ), 1 );
                Delete( Data, 1, 1 );
              End;
          File_Name := Data;
        End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Get_Parameters finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Main Program.

    Set up the trace file if necessary.
    Get the parameters.
    Display the image.

***************************************)

  Var
    File_Name: String;
  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'ViewPicT.Txt', 'Program starting' );
   {$EndIf}
   { Set the window name }
    Name_Window( 'View Picture TrueColor', 'View Program' );
    Get_Parameters( File_Name );
    If File_Name = ''
      then
        Begin
         {$IfDef SkipWrite}
          Error_Dialog( 'No File Specified ', Invalid_Parameter );
         {$Else}
          WriteLn( 'Error, no file specified.' );
          WriteLn( 'Goodbye' );
         {$EndIf} {SkipWrite}
        End
      else
        Begin
          Display( File_Name );
         {$IfNDef SkipWrite}
          WriteLn( 'Thanks for using View Picture' );
          WriteLn( 'CopyRight 2018, 2002, 2001, 1998, 1997 1996, 1992, by P. Renaud.' );
          WriteLn( 'Goodbye' );
         {$EndIf}
        End;
   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
  End.


