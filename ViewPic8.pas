(*****************************************************************************

  View picture 8
    Program version 2.02

  Purpose:
    This program is used to test and demonstrate the abilities of the
      PPToolKit animation subsystems.

  Features:
    Performs image viewing facilities with command line parameter.

  Limitations:
    Needs CGA, EGA or VGA compatable video subsystem to operate.

  Versions
    1.00 - Original version.
    1.10 - Updated code to support Free Pascal compiler.
    1.11 - Updated code to use Trace unit.
    1.20 - Updated code for Delphi and Windows64.
    2.10 - Updated code for updated PicRead 8 unit
    2.01 - Minor updates for Turbo Pascal.
    2.02 - Added timing code for tracing.

  Notes:
    To compile with Turbo Pascal try using this command...
      tpc ViewPic8 /L /B /$D- /$L- /$G-

  Authors:
    Paul Renaud - 2022-2023, 2018-2019, 2015-2016, 2002-2003, 1996-1998, 1992.

  Dedication:
    To my aunt Sucorra.

  Compilers:
    Speed Pascal/2 versions 1.51+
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

*****************************************************************************)

Program ViewPic8( Input, Output );

 { Determine which compiler is building }
  {$I Compiler}

 { Generates additional code for debug tracing }
  {$UnDef Debug}
  {$Define Debug}

 { This switch generates additional tracing code for debugging }
  {$UnDef Trace}
  {$Define Trace}

 { These compilers have no equivilent to GUI, so it must be emulated }
  {$IfDef VirtualPascal}
   {$UnDef GUI}
   {$Define GUI}  { Change this line only for Virtual Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf} {W}
   {$IfDef GUI}
    {&PMType PM}
   {$Else}
    {&PMType NoVIO}
   {$EndIf} {GUI}
   {$UnDef Debug}  { Virtual Pascal has internal memory leaks }
   {$M 64000 }
   {$J+}  { Make constants writeable }
  {$EndIf} {VP}
  {$IfDef FreePascal}
   {$UnDef GUI}
   {$Define GUI}  { Change this line only for Free Pascal }
   {$IfDef WindowsAll}
    {$Define GUI}
   {$EndIf} {W}
   {$IfDef GUI}
    {$AppType GUI}
   {$Else}
    {$AppType Console}
   {$EndIf} {GUI}
  {$EndIf} {FP}
  {$IfDef Delphi}  { Delphi is a one trick pony, no changes possible }
   {$Define GUI}
   {$AppType GUI}
  {$EndIf} {D}
  {$IfNDef Linux}
   {$IfDef GUI}
    {$Define SkipWrite}
   {$EndIf} {GUI}
  {$EndIf} {Linux}

  {$IfDef MSDOS}
   {$Define OverLay}        { Overlay units to increase available memory }
   {$M 65520,66000,655360}  { And use the biggest stack and heap possible }
   {$N+,E+}                 { Use numeric co-processor or emulation }
  {$EndIf}

  Uses
   {$IfDef Overlay}
    Over,  { This unit must be loaded first or program will crash }
   {$EndIf}
    ErrorBse,
    FileIO,
    Images8,
    MiscBase,
    PicRead8,
   {$IfDef Trace}
    Time,
    Trace,
   {$EndIf}
    PPTCrt;

 { For Turbo Pascal, put the following units into overlays }
  {$IfDef Overlay}
   {$O CGALow8}
   {$O ColorBse}
   {$O EGALow8}
   {$O ErrorBse}
   {$O FileIO}
   {$O Generate}
   {$O Images8}
   {$O ImgBase}
   {$O ImgBase8}
   {$O ImgCore8}
   {$O ImgDef8}
   {$O ImgSprt8}
   {$O Inflate}
   {$O IOStrm}
   {$O MemLock}
   {$O MiscBase}
   {$O Palette8}
   {$O PcRdAnm8}
   {$O PcRdGif8}
   {$O PcRdIff8}
   {$O PcRdImg8}
   {$O PcRdJpg8}
   {$O PcRdMac8}
   {$O PcRdPng8}
   {$O PcRdPpm8}
   {$O PcRdPsd8}
   {$O PcRdRas8}
   {$O PcRdSgi8}
   {$O PcRdTif8}
   {$O PcRWBmp8}
   {$O PcRWCel8}
   {$O PcRWFli8}
   {$O PcRWPcx8}
   {$O PcRWTga8}
   {$O PicAnmCr}
   {$O PicBmpCr}
   {$O PicCelCr}
   {$O PicFliCr}
   {$O PicGifCr}
   {$O PicIffCr}
   {$O PicImgCr}
   {$O PicJpgCr}
   {$O PicMacCr}
   {$O PicPcxCr}
   {$O PicPngCr}
   {$O PicPpmCr}
   {$O PicPsdCr}
   {$O PicRasCr}
   {$O PicRdCr8}
   {$O PicRdCrC}
   {$O PicRead8}
   {$O PicSgiCr}
   {$O PicTgaCr}
   {$O PicTifCr}
   {$O PicWrCr8}
   {$O Pixels8}
   {$O PPTCrt}
   {$O Prgrss}
   {$O ScrnBse8}
   {$O ScrnHld8}
   {$O Semaphor}
   {$O Time}
   {$O VESA8}
   {$O VGALow8}
   {$O WrkCore8}
   {$O WrkCoreC}
  {$EndIf} {Overlay}

  Const
   { Defines which palette mode to use }
    Palette_Value: Boolean = False;

   { Defines the highest set of colors }
    Color_Value: Graph_Colors_Range = VESA_Colors;

 {$IfDef Trace}
  Var
   { Defines the trace file if needed }
    Trace_File: Trace_File_Type;
 {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Set graphic mode.

    This function attempts to set the
    graphic mode to the highest possible
    value.  Note that Color value must
    be set to the highest color value at
    the beginning of this function.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

  Function Set_Graphic_Mode: Integer_Type;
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
      Name_Window( 'View Picture 8bit', 'View Picture Program' );
      Repeat
        Okay := Graphic_Mode( Color_Value, Options );
        If not Okay
          then
            Dec( Color_Value );
      Until Okay or ( Color_Value < Low_Colors );
     { Set the return code }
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

  Function Display_Image( Var Data: Pointer; Var Infile: File; Var Frames: Integer; Var Thread: Word ): Integer_Type;
    Var
      My_Result: Integer_Type;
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
     { Set the return code }
      Display_Image := My_Result;
     {$IfDef Trace}
      TWriteLnInt( Trace_File, 'Display_Image finished, result is', My_Result );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(*tp**************************************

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
      My_Result: Integer_Type;
      Infile: File;
      Frames: Integer;
      Thread,
      Progress: Word;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display starting' );
     {$EndIf}
     { Set up the graphic mode. }
      My_Result := Set_Graphic_Mode;
      If My_Result <> 0
        then
          Begin
           {$IfDef SkipWrite}
            Error_Dialog( 'Display: Unsupported Graphic Mode ', My_Result );
           {$Else}
            WriteLn( 'Graphic mode unsupported' );
           {$EndIf} {SkipWrite}
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Display: Graphic_Mode error', My_Result );
           {$EndIf}
          End
        else
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Display: Starting image read' );
           {$EndIf}
            Screen_Clear;
            Data := Nil;
            Assign( Infile, File_Name );
           { Open the file }
            My_Result := File_Reset( Infile, False );
            If My_Result = 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'Display: File_Reset( Infile ) successful' );
                 {$EndIf}
                  Reset_Palette( Palette_Value );
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'Display: Reset_Palette successful' );
                 {$EndIf}
                  My_Result := Thread_SetUp( Thread );
                  If My_Result = 0
                    then
                      Begin
                       {$IfDef Trace}
                        TWriteLn( Trace_File, 'Display: Set_Up_For_Thread successful' );
                        Start_Time := Start_Timer;
                       {$EndIf}
                        My_Result := Image_Read( Infile, Data, Frames, Thread, Progress );
                       {$IfDef Trace}
                        End_Time := End_Timer( Start_Time );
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
                  Image_Dispose( Data );
                End
              else
                Begin
                 {$IfDef Trace}
                  TWriteLnInt( Trace_File, 'Display: File error', My_Result );
                 {$EndIf}
                  Restore_Mode;
                 {$IfDef SkipWrite}
                  Error_Dialog( 'Display: File error ', My_Result );
                 {$Else}
                  WriteLn( 'File error ', My_Result );
                 {$EndIf}
                End;
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Display finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Do help.

    This procedure displays the help
    screen then ends the program.

***************************************)

  Procedure Do_Help;
    Begin
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Do_Help starting' );
     {$EndIf}
     {$IfNDef SkipWrite}
      WriteLn( 'Valid command line parameters are...' );
      WriteLn( '  /C - Forces the program to run in four color CGA mode.' );
      WriteLn( '  /E - Forces the program to run in sixteen color EGA mode.' );
      WriteLn( '  /V - Forces the program to run in two hundred fifty six color VGA mode.' );
      WriteLn( '  /S - Forces the program to run in SuperVGA mode.' );
      WriteLn( '  /P - Uses alternate more specific palette.' );
      WriteLn( '  /? - Displays this help screen' );
      WriteLn( '  filename - defines a image or animation file for the program to attempt' );
      WriteLn( '             to display.' );
      WriteLn( '      Currently supported image types are...' );
      WriteLn( '         BMP, GIF, TGA, PCX, CEL' );
      WriteLn( '      Currently supported animation types are...' );
      WriteLn( '         FLI, FLC, AMN' );
      WriteLn;
      WriteLn( 'Press ENTER to end' );
      ReadLn;
     {$EndIf}
      Halt;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Do_Help finished' );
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
          If Data[ 1 ] in [ '/', '-', '+' ]
            then
              Begin
                If Length( Data ) = 2
                  then
                    Case Upcase( Data[ 2 ] ) of
                      'C':
                        Color_Value := Low_Colors;
                      'E':
                        Color_Value := Medium_Colors;
                      'V':
                        Color_Value := High_Colors;
                      'S':
                        Color_Value := VESA_Colors;
                      'P':
                        Palette_Value := True;
                      '?':
                        Do_Help;
                    End; {case}
              End
            else
              Begin
               {$IfDef OS2}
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
               {$EndIf}
                File_Name := Data;
              End;
          End;
     {$IfDef Trace}
      TWriteLn( Trace_File, 'Get_Parameters finished' );
     {$EndIf}
    End;

{----------------------------------------------------------------------------}

(***************************************

  Program Main.

    Set up the trace file if necessary.
    Get the parameters.
    Display the picture.

***************************************)

  Var
    File_Name: String;
  Begin
   {$IfDef Trace}
    TSetup( Trace_File, 'ViewPic8.Txt', 'Program starting' );
   {$EndIf}
   {$IfDef MSDOS}
    Color_Value := High_Colors;
   {$EndIf}
   { Set the window name }
    Name_Window( 'View Picture 8bit', 'View Program' );
    Get_Parameters( File_Name );
    If File_Name = ''
      then
        Begin
         {$IfDef SkipWrite}
          Error_Dialog( 'No File specified ', 1 );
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
          WriteLn( 'CopyRight 2018, 2002, 1998, 1997, 1996, 1992, by P. Renaud.' );
          WriteLn( 'Goodbye' );
         {$EndIf}
        End;
   {$IfDef Trace}
    TDone( Trace_File, 'Program finished' );
   {$EndIf}
  End.


