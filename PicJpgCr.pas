(*****************************************************************************

  Pic JPEG Core.
    Unit version 1.27

  This unit contains a multi-threaded image reading and decoding object for
    the JFIF (JPEG) type image format.

  Features:
    - Reads images in the JFIF (JPEG) file formats.
    - Complete code recovers from error circumstances.
    - Uses temporary files instead of system memory to minimize heap memory
      useage. ( Manditory for DOS compatability )
    - Multi threaded feature (when activated) attempts faster decoding by
      using seperate threads for each layer. (Little advantage however for
      B/W images)

  Limitations:
    - Currently doesn't support all (progressive) JFIF file types.
    - DOS version is extreamly slow, but works!

  Notes:
    - JPEG is the most complicated image format that I've yet encountered!
    - JPEG while claiming optimal compression, has some features that toss
      this so called optimal compression factor in the toilet.  Most noteable
      of which is the restarting mechanisms.
    - While the JFIF documentation claims that all $FF00 strings in the file
      are to be replaced with $FF when encountered, this appears to ONLY
      apply after the SOS marker.
    - JPEG creators went out of their way to make this format super
      complicated.

  Problems:
    -  Windows version is almost 3 times slower than Linux version and twice
       as slow as OS/2 version on very same hardware.  I think this is
       because the windows file system is slower.

  Versions
    1.00 - Original version works for some JFIF types but not all.
    1.10 - Performed minor improvements.
    1.11 - Updated code for tracing.
    1.12 - Improved code for Windows64.
    1.13 - Minor update for code size.
    1.20 - started support for progressive DCT & many other updates.
    1.21 - Altered code to make PIC in some places.
    1.22 - Enhanced code and added Arm32 code.
    1.23 - Added checks to deal with threaded code, low memory problem.
    1.24 - Minor enhancements for speed.
    1.25 - Added Arm 64-bit assembler code.
    1.26 - Optimized Arm 64-bit assembler code.
    1.27 - More optimizations.

  Authors:
    Paul Renaud - 2015-2025, 1996-1999, 2001-2003.

  Dedication:
    To my Grandmother Sophia - RIP.

  Sources
    JFIF file interchange format by Eric Hamilton (1992)
    Notes on JPEG decoding by Cristi Cuturicu (1999)
    Let's build a JPEG decoder by Imran Nazar (2013)
    JPEG file Layout and Format by DCube Software Tech. (2002)
    Emil Mikulic for the IDCT algorithm. (2001)
    ISO/IEC 10918-1: 1993(E)

  Compilers:
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 3.0+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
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

Unit PicJpgCr;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   { Generates alternative code using additional threads }
    {$UnDef Threads}
    {$Define Threads}

   { Generates alternative code that uses memory instead of file for samples }
    {$UnDef UseMemory}
    {$Define UseMemory}

   {$IfDef TurboPascal}
    {$F+,O+,N+}         { Set up for overlays & numeric coprocessor }
    {$UnDef Threads}    { DOS is single threaded, so no other threads }
    {$UnDef UseMemory}  { DOS must use file to compensate for lack of memory }
   {$EndIf} {MSDOS}


    Uses
      IOStrm,
      MiscBase,
      PicRdCrC,
     {$IfDef Threads}
      Threads,
      ThrdMng,
     {$EndIf}
      Semaphor;

    Const
     { This defines the maximum number of huffman maps a JPEG file is allowed }
      Max_Huffman_Maps = 32;

     { This defines the maximum list amount }
      Max_Huffmap_Values = 256;

     { This defines the maximum supported components }
      Max_Components = 5;

     { This defines the maximum number of Quantization tables allowed }
      Max_Quantization_Tables = 4;

    Type
     { This is used for the thumbnail - DO NOT CHANGE! }
      Color_Map_Type = packed Record
                         Red,
                         Green,
                         Blue: Byte;
                       End;

     { This defines various JPEG types }
      ImageTypes = ( Img_Unknown, BaseLine_DCT, Progressive_DCT, Other );

     { This defines various sample elements }
      Sample_Element_Type = Set of ( Y, Cb, Cr, I, Q );

     { These define various JPEG file structures - DO NOT CHANGE! }
      Component_Structure = packed Record
                              ID,
                              Sampling_Factors,
                              Quantization_Table_Num: Byte;
                            End;
      Data_Value_Type = packed Record
                          Length: Byte;
                          Code: Word;
                          Value: Byte;
                        End;

     { This defines the vector structure }
      Vector_Array_Type = packed Array[ 0 .. 63 ] of LongInt;

     { This defines a vector storage structure }
      Vector_Structure = Record
                           Number,
                           Identity: LongInt;
                           Vector: Vector_Array_Type;
                         End;
      Quantization_Table = Vector_Array_Type;
      Quantization_Table_Pointer = ^Quantization_Table;

     { These define various support structures }
      Huffman_Map_Pointer = ^Huffman_Map;
      Huffman_Map = Object
                      Constructor Start;
                      Destructor Finish;
                      Function Add_To_List( Value: Byte; Code: Word; Length: Byte ): Integer_Type;
                      Function In_List( Code: Word; Length: Byte; Var Value: Byte ): Boolean;
                      Procedure Print_Out_Map( Table_ID: Word );
                     Private
                      Array_Data: packed Array[ 1 .. Max_Huffmap_Values ] of Data_Value_Type;
                      Array_Data_Count: 0 .. Max_Huffmap_Values;
                    End;
      My_Input_Stream_Type = Object( Input_Stream_Type )
                               Found_EOI,
                               Skip_FF00,
                               Must_Restart: Boolean;
                               Constructor Start_Up( Var Source: File; Big_Endian: Boolean; Var My_Result: Integer_Type );
                               Function Get_Next_Byte: Integer_Type; virtual;
                               Function Read_Bits( Var Hold: LongInt; Bits_To_Read: Byte ): Integer_Type; virtual;
                              Private
                               Expected_Check,
                               Current_Byte_Save,
                               Previous_Byte_Save: Byte;
                             End;
      Layer_Info_Type = packed Record
                          DC: LongInt;
                          Vertical_Block_Amount,
                          Horizontal_Block_Amount: Word;
                          Vertical_Block_Size,
                          Horizontal_Block_Size,
                          Vertical_Sampling_Factor,
                          Horizontal_Sampling_Factor: Byte;
                        End;

     { This is the main decoder object structure }
      JPEG_Decoder = Object( Decoder_Base_Type )
                       Phase1,                           { Holds the time required for the first phase }
                       Phase2,                           { Holds the time required for the second phase }
                       Phase3: Real;                     { Holds the time required for the third phase }
                       In_file: My_Input_Stream_Type;    { Holds the input stream }
                       Encoding_Style: Encoding_Type;    { Holds the image encoding style }
                       Sample_Elements: Sample_Element_Type;
                       Constructor Start( Var Infile: File; Var My_Result: Integer_Type );
                       Destructor Finish;
                       Function Decode_JPEG_File( Var Progress: Word ): Integer_Type;
                      { This method may be overridden }
                       Function Read_Comment: Integer_Type; virtual;
                       Function Read_JPEG_Thumbnail( Width, Height: Byte; Var Size: Integer_Type ): Integer_Type; virtual;
                      { These method must be overridden }
                       Function  Allocate_Image( Width, Height: Word ): Integer_Type; virtual;
                       Procedure Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte ); virtual;
                      Private
                       Data: Pointer;                    { Used to hold data block }
                       Identity,                         { Used to verify the object identity }
                       Blocks_Processed,                 { Holds the amount of blocks we have already processed }
                       Samples_Expected,                 { Holds the final number of expected samples }
                       Calculated_Block_Amount: LongInt; { Holds total blocks we expect in all layers of the stream }
                       Data_Size,                        { Holds the size of the data block }
                       Image_Width,                      { holds the image width }
                       Image_Height,                     { holds the image height }
                       Width_Blocks,                     { holds the amount of 8x8 blocks needed for each row }
                       Sample_Width,                     { holds the width of the sample file }
                       Height_Blocks,                    { holds the amount of 8x8 blocks needed for each column }
                       Restart_Interval: Word;           { Holds the restart interval }
                       Data_Type,                        { Holds the current input stream segment type identifier }
                       Precision,                        { or Bits per Sample - Should be 8, 12 or 16 }
                       Components,                       { Holds the number of components: 1=Grayscale, 3,4=Color }
                       Max_Vertical_Sample,              { Holds the max vertical sampling value }
                       Max_Horizontal_Sample: Byte;      { Holds the max horizontal sampling value }
                       ImageType: ImageTypes;            { Identifies what type of JPEG file we got }
                       Huffman_Maps: packed Array[ 0 .. Pred( Max_Huffman_Maps ) ] of Huffman_Map_Pointer;
                       Component_Array: packed Array[ 1 .. Max_Components ] of Component_Structure;
                       Quantization_Array: packed Array[ 0 .. Max_Quantization_Tables ] of Quantization_Table;
                       Layer_Info: packed Array[ 1 .. Max_Components ] of Layer_Info_Type;
                       Y_Stream,                         { Holds the stream for processing the Y layer }
                       Cb_Stream,                        { Holds the stream for processing the Cb layer }
                       Cr_Stream: IO_Stream_Type;        { Holds the stream for processing the Cr layer }
                       Y_File,                           { Holds the Y layer of the file }
                       Cb_File,                          { Holds the Cb layer of the file }
                       Cr_File: File;                    { Holds the Cr layer of the file }
                      {$IfDef UseMemory}
                       Samples: Pointer;                 { Holds an array of samples }
                       Samples_Size: LongInt;            { Holds the size of the samples array }
                      {$Else}
                       Unified_Samples: File;            { Holds the unified samples }
                       Sample_Stream: IO_Stream_Type;    { Holds the sample stream }
                      {$EndIf}
                      {$IfDef Threads}
                       S_Thread,                               { Used to manage the S thread }
                       Y_Thread,                               { Used to manage the Y thread }
                       Cb_Thread,                              { Used to manage the Cb thread }
                       Cr_Thread: Thread_Manager_Pointer_Type; { Used to manage the Cr thread }
                      {$EndIf}
                       Abandon: Boolean;
                       Function Decode_Cb_Samples( Component_Index: Word_Type ): Integer_Type;
                       Function Decode_Cr_Samples( Component_Index: Word_Type ): Integer_Type;
                       Function Decode_JPEG_Block: Integer_Type;
                       Function Decode_Y_Samples( Component_Index: Word_Type ): Integer_Type;
                       Function Extend( Additional, Magnitude: LongInt ): LongInt;
                       Function Finish_Cb_Decode: Integer_Type;
                       Function Finish_Cr_Decode: Integer_Type;
                       Function Finish_Unified_Initialize: Integer_Type;
                       Function Finish_Y_Decode: Integer_Type;
                       Function Get_Max_Sampling_Factor: Integer_Type;
                       Function Initialize_Samples( Number_Of_Samples: LongInt ): Integer_Type;
                       Function Plot_Pixel( X, Y: Word_Type; Value: LongInt;
                                            Update_Routine: Update_Routine_Type ): Integer_Type;
                       Function Read_APP0_Block: Integer_Type;
                       Function Read_DC_Classification( My_Class: LongInt; Var DC_Value: LongInt ): Integer_Type;
                       Function Read_DHT_Block: Integer_Type;
                       Function Read_DQT_Block: Integer_Type;
                       Function Read_Huffman_Code( Table: Word_Type; Var New_Code, New_Value: LongInt ): Integer_Type;
                       Function Read_JPEG_Block: Integer_Type;
                       Function Read_Scan( Var OutFile: Output_Stream_Type; Var Info: Component_Structure; DC_Table,
                                           AC_Table: Byte; Columns, Rows: Word; Var DC: LongInt ): Integer_Type;
                       Function Read_SOF0_Block: Integer_Type;
                       Function Read_SOF2_Block: Integer_Type;
                       Function Read_SOS_BaseLine( Var Progress: Word ): Integer_Type;
                       Function Read_SOS_Progressive( Var Progress: Word ): Integer_Type;
                       Function Read_Vector64( Var My_Vector: Vector_Structure; Var Info: Component_Structure;
                                               DC_Table, AC_Table: Byte; Var DC: LongInt ): Integer_Type;
                       Function Skip_Rest_Of_Block( Block_Count: Integer_Type ): Integer_Type;
                       Function Start_Cb_Decode( Component_Index: Word_Type ): Integer_Type;
                       Function Start_Cr_Decode( Component_Index: Word_Type ): Integer_Type;
                       Function Start_Unified_Initialize( Number_Of_Samples: LongInt ): Integer_Type;
                       Function Start_Y_Decode( Component_Index: Word_Type ): Integer_Type;
                       Function Write_Block( Var In_Stream: IO_Stream_Type; X, Y, X_Width,
                                             Y_Height: Word_Type; Var Q_Table: Quantization_Table;
                                             Update_Routine: Update_Routine_Type ): Integer_Type;
                       Function Write_Cb_Layer( Var In_Stream: IO_Stream_Type; Component_Index: Word_Type ): Integer_Type;
                       Function Write_Cr_Layer( Var In_Stream: IO_Stream_Type; Component_Index: Word_Type ): Integer_Type;
                       Function Write_MCU( Var In_Stream: IO_Stream_Type; Var Q_Table: Quantization_Table;
                                           X, Y, X_Width, Y_Height, V_MCU, H_MCU, V_Size, H_Size: Word_Type;
                                           Update_Routine: Update_Routine_Type ): Integer_Type;
                       Function Write_Sample( X, Y, X_Width, Y_Height: Word_Type; Value: LongInt;
                                              Update_Routine: Update_Routine_Type ): Integer_Type;
                       Function Write_Samples_YCbCr( Var Progress: Word ): Integer_Type;
                       Function Write_Y_Layer( Var In_Stream: IO_Stream_Type; Component_Index: Word_Type ): Integer_Type;
                       Function Read_Restart_Value: Integer_Type;
                     End;

{----------------------------------------------------------------------------}

  Implementation

   { Generates decoder file output for debugging }
    {$UnDef Trace1}
    {$Define noTrace1}

   { Generates huffman map & Input stream file output for debugging }
    {$UnDef Trace2}
    {$Define noTrace2}

   { Generates low level file output for debugging }
    {$UnDef Trace3}
    {$Define noTrace3}

   { Generates additional debugging code }
    {$UnDef Debug}
    {$Define Debug}

   { Generates alternative faster code }
    {$UnDef Faster}
    {$Define Faster}

   { Uses the faster, but slightly less accurate, IDCT routine }
    {$UnDef FastIDCT}
    {$Define FastIDCT}

   { Generates additional debug error code }
    {$Define noErrorDialog}

   { Setup united trace file code }
    {$IfDef Trace1}
     {$Define TraceAll}
    {$EndIf}
    {$IfDef Trace2}
     {$Define TraceAll}
    {$EndIf}
    {$IfDef Trace3}
     {$Define TraceAll}
    {$EndIf}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      Generate,
      MemLock,
     {$IfNDef MSDOS}
     {$IfNDef SpeedPascal}
      SysUtils,
     {$EndIf} {SP}
     {$EndIf} {MSDOS}
     {$IfDef TraceAll}
      StrngUtl,
      Trace,
     {$EndIf} {TraceAll}
     {$IfDef Debug}
      Time,
     {$EndIf}
      Prgrss;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
     {$J+}          { Make constants writeable }
    {$EndIf}

    Const
     { This adjust the code if necessary }
     {$IfDef Little_Endian}
      NeedSwap = True;
     {$Else}
      NeedSwap = False;
     {$EndIf}

     { This defines the acceptable margin of error }
      Margin_Of_Error = 1;

     { These are used for debugging }
      Write_Y = True;
      Write_Cb = True;
      Write_Cr = True;

     { These define the JPEG file codes }
      SOF0 = $C0;  { Start of Frame - Baseline DCT Huffman }
      SOF1 = $C1;  { Start of Frame - Extended sequential DCT huffman }
      SOF2 = $C2;  { Start of Frame - Progresssive DCT huffman }
      SOF3 = $C3;  { Start of Frame - Lossless sequential huffman }
      DHT  = $C4;  { Define Huffman Table }
      SOF5 = $C5;  { Start of Frame - Differential sequential DCT huffman }
      SOF6 = $C6;  { Start of Frame - Differential progressive DCT huffman }
      SOF7 = $C7;  { Start of Frame - Differential lossless sequential huffman }
      JPG  = $C8;  { JPEG extentions arithmetic }
      SOF9 = $C9;  { Start of Frame - Extended sequential DCT arithmetic }
      SOF10 = $CA; { Start of Frame - Progressive DCT arithmetic }
      SOF11 = $CB; { Start of Frame - Lossless sequential arithmetic }
      SOF13 = $CD; { Start of Frame - Differential sequential DCT arithmetic }
      SOF14 = $CE; { Start of Frame - Differential progressive DCT arithmetic }
      SOF15 = $CF; { Start of Frame - Differential lossless sequential arithmetic }

      RST0 = $D0;  { Restart with modulo 8 count 0 }
      RST1 = $D1;  { Restart with modulo 8 count 1 }
      RST2 = $D2;  { Restart with modulo 8 count 2 }
      RST3 = $D3;  { Restart with modulo 8 count 3 }
      RST4 = $D4;  { Restart with modulo 8 count 4 }
      RST5 = $D5;  { Restart with modulo 8 count 5 }
      RST6 = $D6;  { Restart with modulo 8 count 6 }
      RST7 = $D7;  { Restart with modulo 8 count 7 }
      SOI = $D8;   { Start of Image }
      EOI = $D9;   { End of Image }
      SOS = $DA;   { Start of Scan }
      DQT = $DB;   { Define Quantisition Table(s) }
      DNL = $DC;   { Define Number of lines }
      DRI = $DD;   { Define Restart interval }
      DHP = $DE;   { Define Hierarchical progression }
      EXP = $DF;   { Expand reference components }

      APP0 = $E0;  { Application segment 0 }
      APP1 = $E1;  { Application segment 1 }
      APP2 = $E2;  { Application segment 2 }
      APP3 = $E3;  { Application segment 3 }
      APP4 = $E4;  { Application segment 4 }
      APP5 = $E5;  { Application segment 5 }
      APP6 = $E6;  { Application segment 6 }
      APP7 = $E7;  { Application segment 7 }
      APP8 = $E8;  { Application segment 8 }
      APP9 = $E9;  { Application segment 9 }
      APP10 = $EA; { Application segment 10 }
      APP11 = $EB; { Application segment 11 }
      APP12 = $EC; { Application segment 12 }
      APP13 = $ED; { Application segment 13 }
      APP14 = $EE; { Application segment 14 }
      APP15 = $EF; { Application segment 15 }

      JPG0 = $F0;  { JPEG extension 0 }
      JPG1 = $F1;  { JPEG extension 1 }
      JPG2 = $F2;  { JPEG extension 2 }
      JPG3 = $F3;  { JPEG extension 3 }
      JPG4 = $F4;  { JPEG extension 4 }
      JPG5 = $F5;  { JPEG extension 5 }
      JPG6 = $F6;  { JPEG extension 6 }
      JPG7 = $F7;  { JPEG extension 7 }
      JPG8 = $F8;  { JPEG extension 8 }
      JPG9 = $F9;  { JPEG extension 9 }
      JPG10 = $FA; { JPEG extension 10 }
      JPG11 = $FB; { JPEG extension 11 }
      JPG12 = $FC; { JPEG extension 12 }
      JPG13 = $FD; { JPEG extension 13 }

      DAC = $CC;   { Define Arithmetic coding conditionings }
      TEM = $01;   { Temporary - for private use in arithmetic coding }

      COM = $FE;   { Comment }

     { Define extra error codes }
      Internal_Error = 1000;
      Unsupported_Format = 1003;
      Buffer_Overload = 1004;
     {$IfDef Delphi}
      Decode_Error = 210;
     {$Else}
      Decode_Error = 1002;
     {$EndIf}
      Unfinished = 1006;
      Found_End = 1007;

     { Defines default stack size }
     {$IfDef CPU64}
      Thread_Stack_Size = 128000;
     {$Else}
      Thread_Stack_Size = 65000;
     {$EndIf}

     { These define the various image layers }
      Layer_Y  = 1;
      Layer_Cb = 2;
      Layer_Cr = 3;
      Layer_I  = 4;
      Layer_Q  = 5;

     { This is used for object varification }
      Identifier = 7133485;
      Vector_Identifier = 13481786;

     { Used to reorder the elements of the vector }
      Reorder_Indexes: Array[ 0 .. 63 ] of byte =
          ( 0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, 12, 19, 26, 33, 40, 48,
            41, 34, 27, 20, 13, 6, 7, 14, 21, 28, 35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15,
            23, 30, 37, 44, 51, 58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61, 54, 47, 55, 62, 63 );

     { This defines the quality matrix }
(*
      Quality_Matrix: Vector_Array_Type = ( 16, 11, 10, 16, 24, 40, 51, 61,
                                            12, 12, 14, 19, 26, 58, 60, 55,
                                            14, 13, 16, 24, 40, 57, 69, 56,
                                            14, 17, 22, 29, 51, 87, 80, 62,
                                            18, 22, 37, 56, 68, 109, 103, 77,
                                            24, 35, 55, 64, 81, 104, 113, 92,
                                            49, 64, 78, 87, 103, 121, 120, 101,
                                            72, 92, 95, 98, 112, 100, 103, 99 );
*)

     { These values are used for converting colorspace }
      CRed       = 0.299;
      CBlue      = 0.114;
      CGreen     = 0.587;
      Adjust     = 128.5;
      Red_Start  = 2.0 - ( 2.0 * 0.299 );
      Blue_Start = 2.0 - ( 2.0 * 0.114 );

     { These are used for clipping values }
      Minimum    = 255.0;
      Maximum    = 0.0;

    Const
     { These values define where line breaks go }
      Breaks = [ 7, 15, 23, 31, 39, 47, 55, 63 ];

    Type
     { This defines a pointer to the decoder type }
      JPEG_Decoder_Pointer = ^JPEG_Decoder;

     { This structure is used to pass data to the threads }
      Thread_Pass_Data_Type = ^Thread_Pass_Data_Record;
      Thread_Pass_Data_Record = Record
                                  Info: JPEG_Decoder_Pointer;
                                  Samples: LongInt;
                                  Component_Index: Byte;
                                End;

     { These define various parts of the JPEG file: the sizes must be exact.
       PLEASE DO NOT CHANGE! }
      JPEG_Header = packed Record
                      Value1,
                      Value2: Byte;
                    End;
      JPEG_Segment_Type = packed Record
                            Identifier,
                            Segment_Type: Byte;
                          End;
      APP_Block = packed Record
                    Identifier: packed Array[ 0 .. 4 ] of Char;
                    Major_Revision,
                    Minor_Revision,
                    Density_Unit: Byte;
                    X_Density,
                    Y_Density: Word;
                    T_Width,
                    T_Height: Byte;
                  End;
      Component_Data_Type = packed Record
                              Component_ID,
                              Huffman_Tables: Byte;
                            End;
      SOS_Trailing_Block = packed Record
                             SS,
                             SE,
                             A: Byte;
                           End;

     { This is used for re-mapping the vector }
      Matrix_Type = packed Array[ 0 .. 7, 0 .. 7 ] of LongInt;

     { This type is used in the unified samples file }
      Sample_Block_Type = Record
                            Y,
                            Cr,
                            Cb: LongInt;
                           {$IfDef Debug}
                            Number: LongInt;
                            X_Value,
                            Y_Value: Word;
                           {$EndIf}
                          End;

     { This type is used in memory in place of the file }
      Sample_Array_Type = packed Array[ 1 .. ( Memory_Block_Limit div SizeOf( Sample_Block_Type ) ) ] of Sample_Block_Type;
      Sample_Array_Pointer = ^Sample_Array_Type;

   {$IfDef TraceAll}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Convert color-space YCbCr.

    This procedure converts from the Y,
    Cb, Cr colorspace used by the JPEG
    format to the standard Red, Green &
    Blue colorspace used by most all
    computer graphic systems.

***************************************)

    Procedure Convert_ColorSpace_YCbCr( Sample: Sample_Block_Type; Var Output: Color_Map_Type );
      Const
        Title = 'Convert_ColorSpace_YCbCr';
      Var
        My_Red,
        My_Blue,
        My_Green,
        Local_CRed,
        Local_CBlue,
        Local_CGreen,
        Local_Adjust,
       {$IfDef CPU64}
        Local_Minimum,
        Local_Maximum,
       {$EndIf}
        Local_Red_Start,
        Local_Blue_Start: Single;
       {$IfDef Arm64}
        Local_Sample: Sample_Block_Type;  { To bypass a compiler bug }
       {$EndIf}
       {$IfDef Intel32}
        Hold_Red,
        Hold_Blue,
        Hold_Green: LongInt;
       {$EndIf}
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Local_CRed := CRed;
        Local_CBlue := CBlue;
        Local_CGreen := CGreen;
        Local_Adjust := Adjust;
        Local_Red_Start := Red_Start;
        Local_Blue_Start := Blue_Start;
       {$IfDef AMD64}
        Local_Minimum := Minimum;
        Local_Maximum := Maximum;
{revised}
        Asm
         { My_Red := Sample.Cr * Local_Red_Start + Sample.Y }
         { My_Blue := Sample.Cb * Local_Blue_Start + Sample.Y }
          CvtSI2SS Xmm0, Sample.Y
          CvtSI2SS Xmm1, Sample.Cr
          CvtSI2SS Xmm2, Sample.Cb
          MovSS Xmm3, Local_Red_Start
          MovSS Xmm4, Local_Blue_Start
          MulSS Xmm1, Xmm3
          MulSS Xmm2, Xmm4
          AddSS Xmm1, Xmm0
          AddSS Xmm2, Xmm0
          MovSS Xmm6, Xmm1  (* My_Red *)
          MovSS Xmm7, Xmm2  (* My_Green *)
         { My_Green := ( Sample.Y - CBlue * My_Blue - CRed * My_Red ) / CGreen }
          MovSS Xmm3, Local_CBlue
          MovSS Xmm4, Local_CRed
          MovSS Xmm5, Local_CGreen
          MulSS Xmm2, Xmm3
          MulSS Xmm1, Xmm4
          SubSS Xmm0, Xmm2
          SubSS Xmm0, Xmm1
         { Output.Green := Clip( My_Green + 128.0 ) }
          DivSS Xmm0, Xmm5
         { Output.Red := Clip( My_Red + 128.0 ) }
          MovSS Xmm1, Xmm6  (* My_Red *)
         { Output.Blue := Clip( My_Blue + 128.0 ) }
          MovSS Xmm2, Xmm7  (* My_Green *)
          MovSS Xmm3, Local_Adjust
          MovSS Xmm4, Local_Maximum
          MovSS Xmm5, Local_Minimum
          AddSS Xmm0, Xmm3
          AddSS Xmm1, Xmm3
          AddSS Xmm2, Xmm3
          MaxSS Xmm0, Xmm4
          MaxSS Xmm1, Xmm4
          MaxSS Xmm2, Xmm4
          MinSS Xmm0, Xmm5
          MinSS Xmm1, Xmm5
          MinSS Xmm2, Xmm5
          Mov R8, Output
          CvtSS2SI EAx, Xmm0
          CvtSS2SI EBx, Xmm1
          CvtSS2SI ECx, Xmm2
          Mov [ R8 ].Color_Map_Type.Green, Al
          Mov [ R8 ].Color_Map_Type.Red, Bl
          Mov [ R8 ].Color_Map_Type.Blue, Cl
        End [ 'RAx', 'RBx', 'RCx', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
{revised}
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          FInit
          Mov EDi, Output
         { My_Green := ( Sample.Y - CBlue * My_Blue - CRed * My_Red ) / CGreen }
          FILd Sample.Sample_Block_Type.Y
         { My_Blue := Sample.Cb * Local_Blue_Start + Sample.Y }
          FILd Sample.Sample_Block_Type.Cb
          FLd Local_Blue_Start
          FMul
          FIAdd Sample.Sample_Block_Type.Y
          FSt My_Blue
          FLd Local_CBlue
          FMul
          FSub
         { My_Red := Sample.Cr * Local_Red_Start + Sample.Y }
          FILd Sample.Sample_Block_Type.Cr
          FLd Local_Red_Start
          FMul
          FIAdd Sample.Sample_Block_Type.Y
          FSt My_Red
          FLd Local_CRed
          FMul
          FSub
          FLd Local_CGreen
          FDiv
         { Output.Green := Clip( My_Green + 128.0 ) }
          FLd Local_Adjust
          FAdd
          FIStP Hold_Green
         { Output.Red := Clip( My_Red + 128.0 ) }
          FLd My_Red
          FLd Local_Adjust
          FAdd
          FIStP Hold_Red
         { Output.Blue := Clip( My_Blue + 128.0 ) }
          FLd My_Blue
          FLd Local_Adjust
          FAdd
          FIStP Hold_Blue
          FWait
          Mov EAx, Hold_Green
          Cmp EAx, 0
          JG !Over1
          XOR EAx, EAx
          Jmp !Over2
          !Over1:
          Cmp EAx, 255
          JNG !Over2
          Mov Al, 255
          !Over2:
          Mov [ EDi ].Color_Map_Type.Green, Al
          Mov EAx, Hold_Red
          Cmp EAx, 0
          JG !Over4
          XOr EAx, EAx
          Jmp !Over5
          !Over4:
          Cmp EAx, 255
          JNG !Over5
          Mov Al, 255
          !Over5:
          Mov [ EDi ].Color_Map_Type.Red, Al
          Mov EAx, Hold_Blue
          Cmp EAx, 0
          JG !Over7
          XOr EAx, EAx
          Jmp !Over8
          !Over7:
          Cmp EAx, 255
          JNG !Over8
          Mov Al, 255
          !Over8:
          Mov [ EDi ].Color_Map_Type.Blue, Al
        End;
       {$Else}
        Asm
          FInit
          PushAD
          Mov EDi, Output
         { My_Green := ( Sample.Y - CBlue * My_Blue - CRed * My_Red ) / CGreen }
          FILd Sample.Y
         { My_Blue := Sample.Cb * Local_Blue_Start + Sample.Y }
          FILd Sample.Cb
          FMul Local_Blue_Start
          FIAdd Sample.Y
          FSt My_Blue
          FMul Local_CBlue
          FSub
         { My_Red := Sample.Cr * Local_Red_Start + Sample.Y }
          FILd Sample.Cr
          FMul Local_Red_Start
          FIAdd Sample.Y
          FSt My_Red
          FMul Local_CRed
          FSub
          FDiv Local_CGreen
         { Output.Green := Clip( My_Green + 128.0 ) }
          FAdd Local_Adjust
          FIStP Hold_Green
         { Output.Red := Clip( My_Red + 128.0 ) }
          FLd My_Red
          FAdd Local_Adjust
          FIStP Hold_Red
         { Output.Blue := Clip( My_Blue + 128.0 ) }
          FLd My_Blue
          FAdd Local_Adjust
          FIStP Hold_Blue
          FWait
          Mov EAx, Hold_Green
          Mov EDx, 255
          Test EAx, EAx
          JG @Over1
          XOR EAx, EAx
          Jmp @Over2
          @Over1:
          Cmp EAx, EDx
          JNG @Over2
          Mov EAx, EDx
          @Over2:
          Mov [ EDi ].Color_Map_Type.Green, Al
          Mov EAx, Hold_Red
          Test EAx, EAx
          JG @Over4
          XOr EAx, EAx
          Jmp @Over5
          @Over4:
          Cmp EAx, EDx
          JNG @Over5
          Mov EAx, EDx
          @Over5:
          Mov [ EDi ].Color_Map_Type.Red, Al
          Mov EAx, Hold_Blue
          Test EAx, EAx
          JG @Over7
          XOr EAx, EAx
          Jmp @Over8
          @Over7:
          Cmp EAx, EDx
          JNG @Over8
          Mov EAx, EDx
          @Over8:
          Mov [ EDi ].Color_Map_Type.Blue, Al
          PopAD
        End;
       {$EndIf} {SP}
{Revised}
       {$Else}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
         (* My_Red := Sample.Cr * Local_Red_Start + Sample.Y *)
         (* My_Blue := Sample.Cb * Local_Blue_Start + Sample.Y *)
          FLdS S0, Sample.Y
          FLdS S1, Sample.Cr
          FLdS S2, Sample.Cb
          FSItoS S0, S0
          FSItoS S1, S1
          FSItoS S2, S2
          FLdS S3, Local_Red_Start
          FLdS S4, Local_Blue_Start
          FMulS S1, S1, S3
          FMulS S2, S2, S4
          FAddS S1, S1, S0
          FAddS S2, S2, S0
         (* My_Green := ( Sample.Y - CBlue * My_Blue - CRed * My_Red ) / CGreen *)
          FLdS S3, Local_CRed
          FLdS S4, Local_CBlue
          FMulS S3, S1, S3
          FMulS S4, S2, S4
          FSubS S0, S0, S3
          FSubS S0, S0, S4
          FLdS S3, Local_CGreen
          FDivS S0, S0, S3
          LdR R3, Output
          FLdS S4, Local_Adjust
         (* Output.Green := Clip( My_Green + 128.0 ) *)
          FAddS S0, S0, S4
         (* Output.Red := Clip( My_Red + 128.0 ) *)
          FAddS S1, S1, S4
         (* Output.Blue := Clip( My_Blue + 128.0 ) *)
          FAddS S2, S2, S4
          FtoSIS S0, S0
          FtoSIS S1, S1
          FtoSIS S2, S2
          FMRS R0, S0
          FMRS R1, S1
          FMRS R2, S2
          Cmp R0, #0
          MovLt R0, #0
          Cmp R1, #0
          MovLt R1, #0
          Cmp R2, #0
          MovLt R2, #0
          Cmp R0, #255
          MovGt R0, #255
          Cmp R1, #255
          MovGt R1, #255
          Cmp R2, #255
          MovGt R2, #255
          StRB R0, [ R3, Color_Map_Type.Green ]
          StRB R1, [ R3, Color_Map_Type.Red ]
          StRB R2, [ R3, Color_Map_Type.Blue ]
        End [ 'R0', 'R1', 'R2', 'R3', 'S0', 'S1', 'S2', 'S3', 'S4' ];
       {$Else}
        My_Red := Sample.Cr * Local_Red_Start + Sample.Y;
        My_Blue := Sample.Cb * Local_Blue_Start + Sample.Y;
        My_Green := ( Sample.Y - Local_CBlue * My_Blue - Local_CRed * My_Red ) / Local_CGreen;
        Output.Red := Clip( My_Red + 128.0 );
        Output.Blue := Clip( My_Blue + 128.0 );
        Output.Green := Clip( My_Green + 128.0 );
       {$EndIf} {VFP}
       {$Else}
       {$IfDef Arm64}
        Local_Minimum := Minimum;
        Local_Maximum := Maximum;
       { While the compiler should treat SAMPLE as local, as of version 3.2.2,
         it's being treated as a variable parameter, yet doesn't flag my
         assembler code that accessed it's internal parts as invalid! }
        Local_Sample := Sample; { To bypass a compiler bug }
        Asm
         (* My_Red := Sample.Cr * Local_Red_Start + Sample.Y *)
         (* My_Blue := Sample.Cb * Local_Blue_Start + Sample.Y *)
          LdR W0, Local_Sample.Y
          LdR W1, Local_Sample.Cr
          LdR W2, Local_Sample.Cb
          LdR S3, Local_Red_Start
          LdR S4, Local_Blue_Start
         (* My_Green := ( Sample.Y - CBlue * My_Blue - CRed * My_Red ) / CGreen *)
          LdR S5, Local_CRed
          LdR S6, Local_CBlue
          LdR S7, Local_CGreen
          LdR S8, Local_Adjust
          SCvtF S0, W0
          SCvtF S1, W1
          SCvtF S2, W2
          FMAdd S1, S1, S3, S0
          FMAdd S2, S2, S4, S0
          FMSub S0, S1, S5, S0
          FMSub S0, S2, S6, S0
          FDiv S0, S0, S7
          LdR X4, Output
          LdR S3, Local_Maximum
          LdR S4, Local_Minimum
         (* Output.Green := Clip( My_Green + 128.0 ) *)
          FAdd S0, S0, S8
         (* Output.Red := Clip( My_Red + 128.0 ) *)
          FAdd S1, S1, S8
         (* Output.Blue := Clip( My_Blue + 128.0 ) *)
          FAdd S2, S2, S8
          FMax S0, S0, S3
          FMax S1, S1, S3
          FMax S2, S2, S3
          FMin S0, S0, S4
          FMin S1, S1, S4
          FMin S2, S2, S4
          FCvTZS W0, S0
          FCvTZS W1, S1
          FCvTZS W2, S2
          StRB W0, [ X4, Color_Map_Type.Green ]
          StRB W1, [ X4, Color_Map_Type.Red ]
          StRB W2, [ X4, Color_Map_Type.Blue ]
        End [ 'W0', 'W1', 'W2', 'X4', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7', 'S8' ];
       {$Else}
        My_Red := Sample.Cr * Local_Red_Start + Sample.Y;
        My_Blue := Sample.Cb * Local_Blue_Start + Sample.Y;
        My_Green := ( Sample.Y - Local_CBlue * My_Blue - Local_CRed * My_Red ) / Local_CGreen;
        Output.Red := Clip( My_Red + 128.0 );
        Output.Blue := Clip( My_Blue + 128.0 );
        Output.Green := Clip( My_Green + 128.0 );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace3}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Calculate Product and Reorder.

    This procedure calculates the product and
    reorders elements of the vector at the same
    time.

*************************************************)

    Procedure Calculate_Product_and_Reorder( Var Destination_Vector: Vector_Array_Type; Var Table: Quantization_Table );
      Const
        Title = 'Calculate_Product_and_Reorder';
      Var
        Source_Vector: Vector_Array_Type;
        Indexer: Integer_Type;
       {$IfDef Arm}
        Where: Pointer;
       {$EndIf}
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Faster}
       {$IfDef AMD64}
       { This version of the code does the multiplication 4 Long-Integers at a time.
         While it's possible to perform this operation even faster using VMovUPS and VPMulLD,
         It only appears to work properly on certain processors }
        Asm
          Mov RAx, 16
          Mov RBx, Table
          Mov RCx, RAx
          Mov RSi, Destination_Vector
          LEA R8, Source_Vector
          ClD
          @Repeat1:
          MovUPS Xmm0, [ RSi ]
          MovUPS Xmm1, [ RBx ]
          Add RSi, RAx
          Add RBx, RAx
          PMulLD Xmm0, Xmm1
          MovUPS [ R8 ], Xmm0
          Add R8, RAx
          Loop @Repeat1
        End [ 'RAx', 'RBx', 'RCx', 'RSi', 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
         {$IfDef SpeedPascal}
          Mov EBx, Table
          Mov ESi, Destination_Vector
          LEA EDi, Source_Vector
          Mov ECx, 64
          ClD
          !Repeat1:
          LodSD
          IMul dword ptr [ EBx ]
          Add EBx, 4
          StoSD
          Loop !Repeat1
         {$Else}
          PushAD
         { For Indexer := 0 to 63 do }
          Mov EBx, Table
          Mov ESi, Destination_Vector
          LEA EDi, Source_Vector
          Mov ECx, 64
          ClD
          @Repeat1:
         { Source_Vector[ Indexer ] := Destination_Vector[ Indexer ] * Table[ Indexer ] }
          LodSD
          IMul dword ptr [ EBx ]
          Add EBx, 4
          StoSD
          Loop @Repeat1
          PopAD
         {$EndIf} {SP}
        End;
       {$Else}
       {$IfDef Arm32}
        Where := @Source_Vector;  { This bypasses the AdR bug in Free Pascal }
        Asm
          Mov R0, #64
          LdR R1, Where
          LdR R2, Destination_Vector
          LdR R3, Table
          .LRepeat:
          LdR R4, [ R2 ], #4
          LdR R5, [ R3 ], #4
          Mul R4, R4, R5
          StR R4, [ R1 ], #4
          SubS R0, R0, #1
          BGt .LRepeat
        End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
       {$Else}
       {$IfDef Arm64}
        Where := @Source_Vector;  { This bypasses the AdR bug in Free Pascal }
        Asm
          Mov W0, #16
          LdR X1, Where
          LdR X2, Destination_Vector
          LdR X3, Table
          .LRepeat:
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X2 ], #16
          Ld1 { V1.4S }, [ X3 ], #16
          Mul V0.4S, V0.4S, V1.4S
          St1 { V0.4S }, [ X1 ], #16
         {$Else}
          .Long 0x4CDF7840  (* Ld1 {V0.4S},[X2],#16 *)
          .Long 0x4CDF7861  (* Ld1 {V1.4S},[X3],#16 *)
          .Long 0x4EA19C00  (* Mul V0.4S,V0.4S,V1.4S *)
          .Long 0x4C9F7820  (* St1 {V0.4S},[X1],#16 *)
         {$EndIf} {Neon}
          SubS W0, W0, #1
          B.Gt .LRepeat
        End [ 'W0', 'X1', 'X2', 'X3', 'Q0', 'Q1' ];
       {$Else}
        For Indexer := 0 to 63 do
          Source_Vector[ Indexer ] := Destination_Vector[ Indexer ] * Table[ Indexer ];
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        For Indexer := 0 to 63 do
          Destination_Vector[ Reorder_Indexes[ Indexer ] ] := Source_Vector[ Indexer ];
       {$Else}
        Source_Vector := Destination_Vector;
        For Indexer := 0 to 63 do
          Destination_Vector[ Reorder_Indexes[ Indexer ] ] := Source_Vector[ Indexer ] * Table[ Indexer ];
       {$EndIf} {Faster}
       {$IfDef Trace3}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Arithmetic shift right.

    This function takes the value in
    data and shifts it to the right the
    number of bits, taking the sign into
    account since some compilers don't
    work properly with negative values.

***************************************)

    Function Arithmetic_Shift_Right( Data: LongInt; Shift_Amount: Byte ): LongInt;
     {$IfDef SpeedPascal}
      Var
        My_Result: LongInt;
     {$EndIf}
      Begin
       {$IfDef AMD64}
        Asm
          Mov EAx, Data
          Mov Cl, Shift_Amount
          SAR EAx, Cl
          Mov @Result, EAx
        End [ 'RAx', 'RCx' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, Data
          Mov Cl, Shift_Amount
          SAR EAx, Cl
          Mov My_Result, EAx
        End;
        Arithmetic_Shift_Right := My_Result;
       {$Else}
        Asm
          Push EAx
          Push ECx
          Mov EAx, Data
          Mov Cl, Shift_Amount
          SAR EAx, Cl
          Mov @Result, EAx
          Pop ECx
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ax
          Push Cx
          Push Dx
          XOr Cx, Cx
          Mov Ax, word ptr Data
          Mov Dx, word ptr Data + 2
          Mov Cl, Shift_Amount
          JCxZ @Skip
          @Repeat:
          SAR Dx, 1
          RCR Ax, 1
          Loop @Repeat
          @Skip:
          Mov word ptr @Result, Ax
          Mov word ptr @Result + 2, Dx
          Pop Dx
          Pop Cx
          Pop Ax
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Data
          LdRB R1, Shift_Amount
          ASR R0, R0, R1
          StR R0, __Result
        End [ 'R0', 'R1' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR W0, Data
          LdRB W1, Shift_Amount
          ASR W0, W0, W1
          StR W0, __Result
        End [ 'W0', 'W1' ];
       {$Else}
        If Data >= 0
          then
            Arithmetic_Shift_Right := Data shr Shift_Amount
          else
            Arithmetic_Shift_Right := -( ( -Data ) shr Shift_Amount );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Normal IDCT.

    This procedure processes the inverse
    DCT which is the heart of the JPEG
    compression system.

***************************************)

    Procedure Normal_IDCT( Var My_Vector: Vector_Array_Type );
      Const
        PI_Value: Double = Pi / 16.0;
      Var
        Matrix: Matrix_Type absolute My_Vector;
        Z,
        Q,
        Cu,
        Cv,
        Value: Double;
        Source: Matrix_Type;
        S,
        U,
        V,
        X,
        Y: LongInt;
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Normal_IDCT starting' );
       {$EndIf}
        Source := Matrix;
        Value := 1.0 / Sqrt( 2.0 );
        For Y := 0 to 7 do
          For X := 0 to 7 do
            Begin
              Z := 0.0;
              Cv := Value;
              For V := 0 to 7 do
                Begin
                  Cu := Value;
                  For U := 0 to 7 do
                    Begin
                      S := Source[ U, V ];
                      Q := Cu * Cv * S * Cos( Succ( 2 * X ) * U * Pi_Value ) * Cos( Succ( 2 * Y ) * V * Pi_Value );
                      Z := Z + Q;
                      Cu := 1.0;
                    End;
                  Cv := 1.0;
                End;
              Matrix[ X, Y ] := Round( Z / 4.0 );
            End;
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Normal_IDCT finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Fct IDCT.

    This procedure processes the inverse
    DCT. While not as accurate as the
    normal method, this version is close
    and is much faster.

***************************************)

    Procedure FCT_IDCT( Var My_Vector: Vector_Array_Type );
      Const
        C1 = 251;
        S1 = 50;
        C3 = 213;
        S3 = 142;
        R2C6 = 277;
        R2S6 = 669;
        R2 = 181;
        Const1 = -R2C6 - R2S6;
        Const2 = -R2C6 + R2S6;
        Const3 = -C3 - S3;
        Const4 = -C3 + S3;
        Const5 = -C1 - S1;
        Const6 = -C1 + S1;
        Const7 = -R2C6 - R2S6;
        Const8 = -R2C6 + R2S6;
      Var
        Matrix: Matrix_Type absolute My_Vector;
        Row0,
        Row1,
        Row2,
        Row3,
        Row4,
        Row5,
        Row6,
        Row7,
        Row8: LongInt;
        Col0,
        Col1,
        Col2,
        Col3,
        Col4,
        Col5,
        Col6,
        Col7,
        Col8: LongInt;
        Rows: Array[ 0 .. 7, 0 .. 7 ] of LongInt;
        I: Integer_Type;
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'FCT_IDCT starting' );
       {$EndIf}
       { Rows }
        For I := 0 to 7 do
          Begin
           { Stage 4 }
            Row0 := Matrix[ 0, I ] shl 9;
            Row1 := Matrix[ 1, I ] shl 7;
            Row2 := Matrix[ 2, I ];
            Row3 := Matrix[ 3, I ] * R2;
            Row4 := Matrix[ 4, I ] shl 9;
            Row5 := Matrix[ 5, I ] * R2;
            Row6 := Matrix[ 6, I ];
            Row7 := Matrix[ 7, I ] shl 7;
           {$IfDef AMD64}
            Asm
             { Row8 := Row7 + Row1 }
              Mov EAx, Row7
              Mov EBx, Row1
              Add EBx, EAx
             { Row1 := Row1 - Row7 }
              Sub Row1, EAx
              Mov Row8, EBx
             { Row7 := Row0 + Row4 }
              Mov ECx, Row4
              Mov EDx, Row0
              Add EDx, ECx
             { Row0 := Row0 - Row4 }
              Sub Row0, ECx
              Mov Row7, EDx
             { Row4 := Row1 + Row5 }
              Mov EAx, Row1
              Mov EBx, Row5
              Add EAx, EBx
             { Row1 := Row1 - Row5 }
              Sub Row1, EBx
              Mov Row4, EAx
             { Row5 := Row8 + Row3 }
              Mov ECx, Row3
              Mov EDx, Row8
              Add EDx, ECx
             { Row8 := Row8 - Row3 }
              Sub Row8, ECx
              Mov Row5, EDx
             { Row3 := R2c6 * ( Row2 + Row6 ) }
              Mov EAx, Row2
              Mov EBx, R2c6
              Add EAx, Row6
              IMul EBx
              Mov Row3, EAx
             { Row6 := Row3 + Const1 * Row6 }
              Mov EAx, Const1
              IMul Row6
              Add EAx, Row3
              Mov Row6, EAx
             { Row2 := Row3 + Const2 * Row2 }
              Mov EAx, Const2
              IMul Row2
              Add EAx, Row3
              Mov ECx, EAx
             { Row3 := Row7 + Row2 }
              Mov EDx, Row7
              Add EDx, ECx
             { Row7 := Row7 - Row2 }
              Sub Row7, ECx
             { Row2 := Row0 + Row6 }
              Mov EAx, Row6
              Mov Row3, EDx
              Mov EBx, Row0
              Add EBx, EAx
              Mov Row2, EBx
             { Row0 := Row0 - Row6 }
              Sub Row0, EAx
             { Row6 := C3 * ( Row4 + Row5 ) }
              Mov EAx, Row4
              Mov EBx, C3
              Add EAx, Row5
              IMul EBx, EAx
             { Row5 := Arithmetic_Shift_Right( Row6 + Const3 * Row5, 6 ) }
              Mov EAx, Const3
              IMul Row5
              Add EAx, EBx
              SAR EAx, 6
              Mov Row5, EAx
             { Row4 := Arithmetic_Shift_Right( Row6 + Const4 * Row4, 6 ) }
              Mov EAx, Const4
              IMul Row4
              Add EAx, EBx
              SAR EAx, 6
              Mov Row4, EAx
             { Row6 := C1 * ( Row1 + Row8 ) }
              Mov EAx, C1
              Mov EBx, Row1
              Add EBx, Row8
              IMul EBx, EAx
             { Row1 := Arithmetic_Shift_Right( Row6 + Const5 * Row1, 6 ) }
              Mov EAx, Const5
              IMul Row1
              Add EAx, EBx
              SAR EAx, 6
              Mov Row1, EAx
             { Row8 := Arithmetic_Shift_Right( Row6 + Const6 * Row8, 6 ) }
              Mov EAx, Const6
              IMul Row8
              Add EAx, EBx
              SAR EAx, 6
              Mov Row8, EAx
             { Inc( Row7, 512 ) }
              Mov EBx, 512
              Add Row7, EBx
             { Inc( Row2, 512 ) }
              Add Row2, EBx
             { Inc( Row0, 512 ) }
              Add Row0, EBx
             { Inc( Row3, 512 ) }
              Add Row3, EBx
            End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
           {$Else}
           {$IfDef Intel32}
           {$IfDef SpeedPascal}
            Asm
             { Row8 := Row7 + Row1 }
              Mov EAx, Row7
              Mov EBx, Row1
              Add EBx, EAx
             { Row1 := Row1 - Row7 }
              Sub Row1, EAx
              Mov Row8, EBx
             { Row7 := Row0 + Row4 }
              Mov ECx, Row4
              Mov EDx, Row0
              Add EDx, ECx
             { Row0 := Row0 - Row4 }
              Sub Row0, ECx
              Mov Row7, EDx
             { Row4 := Row1 + Row5 }
              Mov EAx, Row1
              Mov EBx, Row5
              Add EAx, EBx
             { Row1 := Row1 - Row5 }
              Sub Row1, EBx
              Mov Row4, EAx
             { Row5 := Row8 + Row3 }
              Mov ECx, Row3
              Mov EDx, Row8
              Add EDx, ECx
             { Row8 := Row8 - Row3 }
              Sub Row8, ECx
              Mov Row5, EDx
             { Row3 := R2c6 * ( Row2 + Row6 ) }
              Mov EAx, Row2
              Add EAx, Row6
              Mov EBx, R2c6
              IMul EBx
              Mov Row3, EAx
             { Row6 := Row3 + Const1 * Row6 }
              Mov EAx, Const1
              IMul dword ptr Row6
              Add EAx, Row3
              Mov Row6, EAx
             { Row2 := Row3 + Const2 * Row2 }
              Mov EAx, Const2
              IMul dword ptr Row2
              Add EAx, Row3
              Mov ECx, EAx
             { Row3 := Row7 + Row2 }
              Mov EDx, Row7
              Add EDx, ECx
             { Row7 := Row7 - Row2 }
              Sub Row7, ECx
             { Row2 := Row0 + Row6 }
              Mov EAx, Row6
              Mov Row3, EDx
              Mov EBx, Row0
              Add EBx, EAx
              Mov Row2, EBx
             { Row0 := Row0 - Row6 }
              Sub Row0, EAx
             { Row6 := C3 * ( Row4 + Row5 ) }
              Mov EAx, Row4
              Mov EBx, C3
              Add EAx, Row5
              IMul EBx
              Mov EBx, EAx
             { Row5 := Arithmetic_Shift_Right( Row6 + Const3 * Row5, 6 ) }
              Mov EAx, Const3
              IMul dword ptr Row5
              Add EAx, EBx
              SAR EAx, 6
              Mov Row5, EAx
             { Row4 := Arithmetic_Shift_Right( Row6 + Const4 * Row4, 6 ) }
              Mov EAx, Const4
              IMul dword ptr Row4
              Add EAx, EBx
              SAR EAx, 6
              Mov Row4, EAx
             { Row6 := C1 * ( Row1 + Row8 ) }
              Mov EAx, C1
              Mov EBx, Row1
              Add EBx, Row8
              IMul EBx
              Mov EBx, EAx
             { Row1 := Arithmetic_Shift_Right( Row6 + Const5 * Row1, 6 ) }
              Mov EAx, Const5
              IMul dword ptr Row1
              Add EAx, EBx
              SAR EAx, 6
              Mov Row1, EAx
             { Row8 := Arithmetic_Shift_Right( Row6 + Const6 * Row8, 6 ) }
              Mov EAx, Const6
              IMul dword ptr Row8
              Add EAx, EBx
              SAR EAx, 6
              Mov Row8, EAx
             { Inc( Row7, 512 ) }
              Mov EBx, 512
              Add Row7, EBx
             { Inc( Row2, 512 ) }
              Add Row2, EBx
             { Inc( Row0, 512 ) }
              Add Row0, EBx
             { Inc( Row3, 512 ) }
              Add Row3, EBx
            End;
           {$Else}
            Asm
              Push EAx
              Push EBx
              Push ECx
              Push EDx
             { Row8 := Row7 + Row1 }
              Mov EAx, Row7
              Mov EBx, Row1
              Add EBx, EAx
             { Row1 := Row1 - Row7 }
              Sub Row1, EAx
              Mov Row8, EBx
             { Row7 := Row0 + Row4 }
              Mov ECx, Row4
              Mov EDx, Row0
              Add EDx, ECx
             { Row0 := Row0 - Row4 }
              Sub Row0, ECx
              Mov Row7, EDx
             { Row4 := Row1 + Row5 }
              Mov EAx, Row1
              Mov EBx, Row5
              Add EAx, EBx
             { Row1 := Row1 - Row5 }
              Sub Row1, EBx
              Mov Row4, EAx
             { Row5 := Row8 + Row3 }
              Mov ECx, Row3
              Mov EDx, Row8
              Add EDx, ECx
             { Row8 := Row8 - Row3 }
              Sub Row8, ECx
              Mov Row5, EDx
             { Row3 := R2c6 * ( Row2 + Row6 ) }
              Mov EAx, Row2
              Add EAx, Row6
              Mov EBx, R2c6
              IMul EBx
              Mov Row3, EAx
             { Row6 := Row3 + Const1 * Row6 }
              Mov EAx, Const1
              IMul Row6
              Add EAx, Row3
              Mov Row6, EAx
             { Row2 := Row3 + Const2 * Row2 }
              Mov EAx, Const2
              IMul Row2
              Add EAx, Row3
              Mov ECx, EAx
             { Row3 := Row7 + Row2 }
              Mov EDx, Row7
              Add EDx, ECx
             { Row7 := Row7 - Row2 }
              Sub Row7, ECx
             { Row2 := Row0 + Row6 }
              Mov EAx, Row6
              Mov Row3, EDx
              Mov EBx, Row0
              Add EBx, EAx
              Mov Row2, EBx
             { Row0 := Row0 - Row6 }
              Sub Row0, EAx
             { Row6 := C3 * ( Row4 + Row5 ) }
              Mov EAx, Row4
              Mov EBx, C3
              Add EAx, Row5
              IMul EBx
              Mov EBx, EAx
             { Row5 := Arithmetic_Shift_Right( Row6 + Const3 * Row5, 6 ) }
              Mov EAx, Const3
              IMul Row5
              Add EAx, EBx
              SAR EAx, 6
              Mov Row5, EAx
             { Row4 := Arithmetic_Shift_Right( Row6 + Const4 * Row4, 6 ) }
              Mov EAx, Const4
              IMul Row4
              Add EAx, EBx
              SAR EAx, 6
              Mov Row4, EAx
             { Row6 := C1 * ( Row1 + Row8 ) }
              Mov EAx, C1
              Mov EBx, Row1
              Add EBx, Row8
              IMul EBx
              Mov EBx, EAx
             { Row1 := Arithmetic_Shift_Right( Row6 + Const5 * Row1, 6 ) }
              Mov EAx, Const5
              IMul Row1
              Add EAx, EBx
              SAR EAx, 6
              Mov Row1, EAx
             { Row8 := Arithmetic_Shift_Right( Row6 + Const6 * Row8, 6 ) }
              Mov EAx, Const6
              IMul Row8
              Add EAx, EBx
              SAR EAx, 6
              Mov Row8, EAx
             { Inc( Row7, 512 ) }
              Mov EBx, 512
              Add Row7, EBx
             { Inc( Row2, 512 ) }
              Add Row2, EBx
             { Inc( Row0, 512 ) }
              Add Row0, EBx
             { Inc( Row3, 512 ) }
              Add Row3, EBx
              Pop EDx
              Pop ECx
              Pop EBx
              Pop EAx
            End;
           {$EndIf} {SP}
           {$Else}
           {$IfDef Arm32}
            Asm
              LdR R0, Row0
              LdR R1, Row1
              LdR R3, Row3
              LdR R4, Row4
              LdR R5, Row5
              LdR R7, Row7
              LdR R8, Row8
             (* Row8 := Row7 + Row1 *)
              Add R8, R7, R1
             (* Row1 := Row1 - Row7 *)
              Sub R1, R1, R7
             (* Row7 := Row0 + Row4 *)
              Add R7, R0, R4
             (* Row0 := Row0 - Row4 *)
              Sub R0, R0, R4
             (* Row4 := Row1 + Row5 *)
              Add R4, R1, R5
             (* Row1 := Row1 - Row5 *)
              Sub R1, R1, R5
             (* Row5 := Row8 + Row3 *)
              Add R5, R8, R3
             (* Row8 := Row8 - Row3 *)
              Sub R8, R8, R3
              StR R0, Row0
              StR R1, Row1
              StR R4, Row4
              StR R5, Row5
              StR R7, Row7
              StR R8, Row8
            End [ 'R0', 'R1', 'R3', 'R4', 'R5', 'R7', 'R8' ];
            Row3 := R2c6 * ( Row2 + Row6 );
            Row6 := Row3 + Const1 * Row6;
            Row2 := Row3 + Const2 * Row2;
            Asm
              LdR R0, Row0
              LdR R2, Row2
              LdR R6, Row6
              LdR R7, Row7
             (* Row3 := Row7 + Row2 *)
              Add R3, R7, R2
             (* Row7 := Row7 - Row2 *)
              Sub R7, R7, R2
             (* Row2 := Row0 + Row6 *)
              Add R2, R0, R6
             (* Row0 := Row0 - Row6 *)
              Sub R0, R0, R6
              StR R3, Row3
              StR R7, Row7
              StR R2, Row2
              StR R0, Row0
            End [ 'R0', 'R2', 'R3', 'R6', 'R7' ];
            Row6 := C3 * ( Row4 + Row5 );
            Row5 := Arithmetic_Shift_Right( Row6 + Const3 * Row5, 6 );
            Row4 := Arithmetic_Shift_Right( Row6 + Const4 * Row4, 6 );
            Row6 := C1 * ( Row1 + Row8 );
            Row1 := Arithmetic_Shift_Right( Row6 + Const5 * Row1, 6 );
            Row8 := Arithmetic_Shift_Right( Row6 + Const6 * Row8, 6 );
            Asm
              LdR R0, Row0
              LdR R2, Row2
              LdR R3, Row3
              LdR R7, Row7
             (* Inc( Row0, 512 ) *)
              Add R0, R0, #512
             (* Inc( Row2, 512 ) *)
              Add R2, R2, #512
             (* Inc( Row3, 512 ) *)
              Add R3, R3, #512
             (* Inc( Row7, 512 ) *)
              Add R7, R7, #512
              StR R0, Row0
              StR R2, Row2
              StR R3, Row3
              StR R7, Row7
            End [ 'R0', 'R2', 'R3', 'R7' ];
           {$Else}
           {$IfDef Arm64}
            Asm
              LdR W0, Row0
              LdR W1, Row1
              LdR W3, Row3
              LdR W4, Row4
              LdR W5, Row5
              LdR W7, Row7
              LdR W8, Row8
             (* Row8 := Row7 + Row1 *)
              Add W8, W7, W1
             (* Row1 := Row1 - Row7 *)
              Sub W1, W1, W7
             (* Row7 := Row0 + Row4 *)
              Add W7, W0, W4
             (* Row0 := Row0 - Row4 *)
              Sub W0, W0, W4
             (* Row4 := Row1 + Row5 *)
              Add W4, W1, W5
             (* Row1 := Row1 - Row5 *)
              Sub W1, W1, W5
             (* Row5 := Row8 + Row3 *)
              Add W5, W8, W3
             (* Row8 := Row8 - Row3 *)
              Sub W8, W8, W3
              StR W0, Row0
              StR W1, Row1
              StR W4, Row4
              StR W5, Row5
              StR W7, Row7
              StR W8, Row8
            End [ 'W0', 'W1', 'W3', 'W4', 'W5', 'W7', 'W8' ];
            Row3 := R2c6 * ( Row2 + Row6 );
            Row6 := Row3 + Const1 * Row6;
            Row2 := Row3 + Const2 * Row2;
            Asm
              LdR W0, Row0
              LdR W2, Row2
              LdR W6, Row6
              LdR W7, Row7
             (* Row3 := Row7 + Row2 *)
              Add W3, W7, W2
             (* Row7 := Row7 - Row2 *)
              Sub W7, W7, W2
             (* Row2 := Row0 + Row6 *)
              Add W2, W0, W6
             (* Row0 := Row0 - Row6 *)
              Sub W0, W0, W6
              StR W3, Row3
              StR W7, Row7
              StR W2, Row2
              StR W0, Row0
            End [ 'W0', 'W2', 'W3', 'W6', 'W7' ];
            Row6 := C3 * ( Row4 + Row5 );
            Row5 := Arithmetic_Shift_Right( Row6 + Const3 * Row5, 6 );
            Row4 := Arithmetic_Shift_Right( Row6 + Const4 * Row4, 6 );
            Row6 := C1 * ( Row1 + Row8 );
            Row1 := Arithmetic_Shift_Right( Row6 + Const5 * Row1, 6 );
            Row8 := Arithmetic_Shift_Right( Row6 + Const6 * Row8, 6 );
            Asm
              LdR W0, Row0
              LdR W2, Row2
              LdR W3, Row3
              LdR W7, Row7
             (* Inc( Row0, 512 ) *)
              Add W0, W0, #512
             (* Inc( Row2, 512 ) *)
              Add W2, W2, #512
             (* Inc( Row3, 512 ) *)
              Add W3, W3, #512
             (* Inc( Row7, 512 ) *)
              Add W7, W7, #512
              StR W0, Row0
              StR W2, Row2
              StR W3, Row3
              StR W7, Row7
            End [ 'W0', 'W2', 'W3', 'W7' ];
           {$Else}
            Row8 := Row7 + Row1;
            Row1 := Row1 - Row7;
           { Stage 3 }
            Row7 := Row0 + Row4;
            Row0 := Row0 - Row4;
            Row4 := Row1 + Row5;
            Row1 := Row1 - Row5;
            Row5 := Row8 + Row3;
            Row8 := Row8 - Row3;
            Row3 := R2c6 * ( Row2 + Row6 );
            Row6 := Row3 + Const1 * Row6;
            Row2 := Row3 + Const2 * Row2;
           { Stage 2 }
            Row3 := Row7 + Row2;
            Row7 := Row7 - Row2;
            Row2 := Row0 + Row6;
            Row0 := Row0 - Row6;
            Row6 := C3 * ( Row4 + Row5 );
            Row5 := Arithmetic_Shift_Right( Row6 + Const3 * Row5, 6 );
            Row4 := Arithmetic_Shift_Right( Row6 + Const4 * Row4, 6 );
            Row6 := C1 * ( Row1 + Row8 );
            Row1 := Arithmetic_Shift_Right( Row6 + Const5 * Row1, 6 );
            Row8 := Arithmetic_Shift_Right( Row6 + Const6 * Row8, 6 );
           { Stage 1 }
            Inc( Row7, 512 );
            Inc( Row2, 512 );
            Inc( Row0, 512 );
            Inc( Row3, 512 );
           {$EndIf} {Arm64}
           {$EndIf} {Arm32}
           {$EndIf} {Intel32}
           {$EndIf} {AMD64}
            Rows[ I, 0 ] := Arithmetic_Shift_Right( Row3 + Row4, 10 );
            Rows[ I, 1 ] := Arithmetic_Shift_Right( Row2 + Row8, 10 );
            Rows[ I, 2 ] := Arithmetic_Shift_Right( Row0 + Row1, 10 );
            Rows[ I, 3 ] := Arithmetic_Shift_Right( Row7 + Row5, 10 );
            Rows[ I, 4 ] := Arithmetic_Shift_Right( Row7 - Row5, 10 );
            Rows[ I, 5 ] := Arithmetic_Shift_Right( Row0 - Row1, 10 );
            Rows[ I, 6 ] := Arithmetic_Shift_Right( Row2 - Row8, 10 );
            Rows[ I, 7 ] := Arithmetic_Shift_Right( Row3 - Row4, 10 );
          End;
       { Cols }
        For I := 0 to 7 do
          Begin
           { Stage 4 }
            Col0 := Rows[ 0, I ] shl 9;
            Col1 := Rows[ 1, I ] shl 7;
            Col2 := Rows[ 2, I ];
            Col3 := Rows[ 3, I ] * R2;
            Col4 := Rows[ 4, I ] shl 9;
            Col5 := Rows[ 5, I ] * R2;
            Col6 := Rows[ 6, I ];
            Col7 := Rows[ 7, I ] shl 7;
           {$IfDef AMD64}
            Asm
             { Col8 := Col1 + Col7 }
              Mov EAx, Col7
              Mov EBx, Col1
              Add EBx, EAx
             { Col1 := Col1 - Col7 }
              Sub Col1, EAx
              Mov Col8, EBx
             { Col7 := Col0 + Col4 }
              Mov ECx, Col4
              Mov EDx, Col0
              Add EDx, ECx
             { Col0 := Col0 - Col4 }
              Sub Col0, ECx
              Mov Col7, EDx
             { Col4 := Col1 + Col5 }
              Mov EAx, Col1
              Mov EBx, Col5
              Add EAx, EBx
             { Col1 := Col1 - Col5 }
              Sub Col1, EBx
              Mov Col4, EAx
             { Col5 := Col8 + Col3 }
              Mov ECx, Col8
              Mov EDx, Col3
              Add ECx, EDx
             { Col8 := Col8 - Col3 }
              Sub Col8, EDx
             { Col3 := R2c6 * ( Col2 + Col6 ) }
              Mov EBx, Col2
              Mov Col5, ECx
              Mov EAx, R2C6
              Add EBx, Col6
              IMul EBx, EAx
             { Col6 := Col3 + Const7 * Col6 }
              Mov EAx, Const7
              IMul Col6
              Add EAx, EBx
              Mov Col6, EAx
             { Col2 := Col3 + Const8 * Col2 }
              Mov EAx, Const8
              IMul Col2
              Add EAx, EBx
             { Col3 := Col7 + Col2 }
              Mov EBx, Col7
              Add EBx, EAx
             { Col7 := Col7 - Col2 }
              Sub Col7, EAx
              Mov Col3, EBx
             { Col2 := Col0 + Col6 }
              Mov EAx, Col6
              Mov EBx, Col0
              Add EBx, EAx
              Mov Col2, EBx
             { Col0 := Col0 - Col6 }
              Sub Col0, EAx
             { Col4 := Arithmetic_Shift_Right( Col4, 6 ) }
              SAR Col4, 6
             { Col5 := Arithmetic_Shift_Right( Col5, 6 ) }
              SAR Col5, 6
             { Col1 := Arithmetic_Shift_Right( Col1, 6 ) }
              SAR Col1, 6
             { Col8 := Arithmetic_Shift_Right( Col8, 6 ) }
              SAR Col8, 6
             { Col6 := C3 * ( Col4 + Col5 ) }
              Mov EAx, C3
              Mov EBx, Col4
              Add EBx, Col5
              IMul EBx, EAx
             { Col5 := ( Col6 + Const3 * Col5 ) }
              Mov EAx, Const3
              IMul Col5
              Add EAx, EBx
              Mov Col5, EAx
             { Col4 := ( Col6 + Const4 * Col4 ) }
              Mov EAx, Const4
              IMul Col4
              Add EAx, EBx
              Mov Col4, EAx
             { Col6 := C1 * ( Col1 + Col8 ) }
              Mov EAx, C1
              Mov EBx, Col1
              Add EBx, Col8
              IMul EBx
              Mov Col6, EAx
             { Col1 := ( Col6 + Const5 * Col1 ) }
              Mov EAx, Const5
              IMul Col1
              Add EAx, Col6
              Mov Col1, EAx
             { Col8 := ( Col6 + Const6 * Col8 ) }
              Mov EAx, Const6
              IMul Col8
              Add EAx, Col6
              Mov Col8, EAx
             { Inc( Col7, 1024 ) }
              Mov EBx, 1024
              Add Col7, EBx
             { Inc( Col2, 1024 ) }
              Add Col2, EBx
             { Inc( Col0, 1024 ) }
              Add Col0, EBx
             { Inc( Col3, 1024 ) }
              Add Col3, EBx
            End [ 'RAx', 'RBx', 'RCx', 'RDx' ];
           {$Else}
           {$IfDef Intel32}
           {$IfDef SpeedPascal}
            Asm
             { Col8 := Col1 + Col7 }
              Mov EAx, Col7
              Mov EBx, Col1
              Add EBx, EAx
             { Col1 := Col1 - Col7 }
              Sub Col1, EAx
              Mov Col8, EBx
             { Col7 := Col0 + Col4 }
              Mov ECx, Col4
              Mov EDx, Col0
              Add EDx, ECx
             { Col0 := Col0 - Col4 }
              Sub Col0, ECx
              Mov Col7, EDx
             { Col4 := Col1 + Col5 }
              Mov EAx, Col1
              Mov EBx, Col5
              Add EAx, EBx
             { Col1 := Col1 - Col5 }
              Sub Col1, EBx
              Mov Col4, EAx
             { Col5 := Col8 + Col3 }
              Mov ECx, Col8
              Mov EDx, Col3
              Add ECx, EDx
             { Col8 := Col8 - Col3 }
              Sub Col8, EDx
             { Col3 := R2c6 * ( Col2 + Col6 ) }
              Mov EBx, Col2
              Mov Col5, ECx
              Mov EAx, R2C6
              Add EBx, Col6
              IMul EBx
              Mov EBx, EAx
             { Col6 := Col3 + Const7 * Col6 }
              Mov EAx, Const7
              IMul dword ptr Col6
              Add EAx, EBx
              Mov Col6, EAx
             { Col2 := Col3 + Const8 * Col2 }
              Mov EAx, Const8
              IMul dword ptr Col2
              Add EAx, EBx
             { Col3 := Col7 + Col2 }
              Mov EBx, Col7
              Add EBx, EAx
             { Col7 := Col7 - Col2 }
              Sub Col7, EAx
              Mov Col3, EBx
             { Col2 := Col0 + Col6 }
              Mov EAx, Col6
              Mov EBx, Col0
              Add EBx, EAx
              Mov Col2, EBx
             { Col0 := Col0 - Col6 }
              Sub Col0, EAx
             { Col4 := Arithmetic_Shift_Right( Col4, 6 ) }
              SAR Col4, 6
             { Col5 := Arithmetic_Shift_Right( Col5, 6 ) }
              SAR Col5, 6
             { Col1 := Arithmetic_Shift_Right( Col1, 6 ) }
              SAR Col1, 6
             { Col8 := Arithmetic_Shift_Right( Col8, 6 ) }
              SAR Col8, 6
             { Col6 := C3 * ( Col4 + Col5 ) }
              Mov EAx, C3
              Mov EBx, Col4
              Add EBx, Col5
              IMul EBx
              Mov EBx, EAx
             { Col5 := ( Col6 + Const3 * Col5 ) }
              Mov EAx, Const3
              IMul dword ptr Col5
              Add EAx, EBx
              Mov Col5, EAx
             { Col4 := ( Col6 + Const4 * Col4 ) }
              Mov EAx, Const4
              IMul dword ptr Col4
              Add EAx, EBx
              Mov Col4, EAx
             { Col6 := C1 * ( Col1 + Col8 ) }
              Mov EAx, C1
              Mov EBx, Col1
              Add EBx, Col8
              IMul EBx
              Mov Col6, EAx
             { Col1 := ( Col6 + Const5 * Col1 ) }
              Mov EAx, Const5
              IMul dword ptr Col1
              Add EAx, Col6
              Mov Col1, EAx
             { Col8 := ( Col6 + Const6 * Col8 ) }
              Mov EAx, Const6
              IMul dword ptr Col8
              Add EAx, Col6
              Mov Col8, EAx
             { Inc( Col7, 1024 ) }
              Mov EBx, 1024
              Add Col7, EBx
             { Inc( Col2, 1024 ) }
              Add Col2, EBx
             { Inc( Col0, 1024 ) }
              Add Col0, EBx
             { Inc( Col3, 1024 ) }
              Add Col3, EBx
            End;
           {$Else}
            Asm
              Push EAx
              Push EBx
              Push ECx
              Push EDx
             { Col8 := Col1 + Col7 }
              Mov EAx, Col7
              Mov EBx, Col1
              Add EBx, EAx
             { Col1 := Col1 - Col7 }
              Sub Col1, EAx
              Mov Col8, EBx
             { Col7 := Col0 + Col4 }
              Mov ECx, Col4
              Mov EDx, Col0
              Add EDx, ECx
             { Col0 := Col0 - Col4 }
              Sub Col0, ECx
              Mov Col7, EDx
             { Col4 := Col1 + Col5 }
              Mov EAx, Col1
              Mov EBx, Col5
              Add EAx, EBx
             { Col1 := Col1 - Col5 }
              Sub Col1, EBx
              Mov Col4, EAx
             { Col5 := Col8 + Col3 }
              Mov ECx, Col8
              Mov EDx, Col3
              Add ECx, EDx
             { Col8 := Col8 - Col3 }
              Sub Col8, EDx
             { Col3 := R2c6 * ( Col2 + Col6 ) }
              Mov EBx, Col2
              Mov Col5, ECx
              Mov EAx, R2C6
              Add EBx, Col6
              IMul EBx
              Mov EBx, EAx
             { Col6 := Col3 + Const7 * Col6 }
              Mov EAx, Const7
              IMul Col6
              Add EAx, EBx
              Mov Col6, EAx
             { Col2 := Col3 + Const8 * Col2 }
              Mov EAx, Const8
              IMul Col2
              Add EAx, EBx
             { Col3 := Col7 + Col2 }
              Mov EBx, Col7
              Add EBx, EAx
             { Col7 := Col7 - Col2 }
              Sub Col7, EAx
              Mov Col3, EBx
             { Col2 := Col0 + Col6 }
              Mov EAx, Col6
              Mov EBx, Col0
              Add EBx, EAx
              Mov Col2, EBx
             { Col0 := Col0 - Col6 }
              Sub Col0, EAx
             { Col4 := Arithmetic_Shift_Right( Col4, 6 ) }
              SAR Col4, 6
             { Col5 := Arithmetic_Shift_Right( Col5, 6 ) }
              SAR Col5, 6
             { Col1 := Arithmetic_Shift_Right( Col1, 6 ) }
              SAR Col1, 6
             { Col8 := Arithmetic_Shift_Right( Col8, 6 ) }
              SAR Col8, 6
             { Col6 := C3 * ( Col4 + Col5 ) }
              Mov EAx, C3
              Mov EBx, Col4
              Add EBx, Col5
              IMul EBx
              Mov EBx, EAx
             { Col5 := ( Col6 + Const3 * Col5 ) }
              Mov EAx, Const3
              IMul Col5
              Add EAx, EBx
              Mov Col5, EAx
             { Col4 := ( Col6 + Const4 * Col4 ) }
              Mov EAx, Const4
              IMul Col4
              Add EAx, EBx
              Mov Col4, EAx
             { Col6 := C1 * ( Col1 + Col8 ) }
              Mov EAx, C1
              Mov EBx, Col1
              Add EBx, Col8
              IMul EBx
              Mov Col6, EAx
             { Col1 := ( Col6 + Const5 * Col1 ) }
              Mov EAx, Const5
              IMul Col1
              Add EAx, Col6
              Mov Col1, EAx
             { Col8 := ( Col6 + Const6 * Col8 ) }
              Mov EAx, Const6
              IMul Col8
              Add EAx, Col6
              Mov Col8, EAx
             { Inc( Col7, 1024 ) }
              Mov EBx, 1024
              Add Col7, EBx
             { Inc( Col2, 1024 ) }
              Add Col2, EBx
             { Inc( Col0, 1024 ) }
              Add Col0, EBx
             { Inc( Col3, 1024 ) }
              Add Col3, EBx
              Pop EDx
              Pop ECx
              Pop EBx
              Pop EAx
            End;
           {$EndIf} {SP}
           {$Else}
           {$IfDef Arm32}
            Asm
              LdR R0, Col0
              LdR R1, Col1
              LdR R3, Col3
              LdR R4, Col4
              LdR R5, Col5
              LdR R7, Col7
              LdR R8, Col8
             (* Col8 := Col1 + Col7 *)
              Add R8, R1, R7
             (* Col1 := Col1 - Col7 *)
              Sub R1, R1, R7
             (* Col7 := Col0 + Col4 *)
              Add R7, R0, R4
             (* Col0 := Col0 - Col4 *)
              Sub R0, R0, R4
             (* Col4 := Col1 + Col5 *)
              Add R4, R1, R5
             (* Col1 := Col1 - Col5 *)
              Sub R1, R1, R5
             (* Col5 := Col8 + Col3 *)
              Add R5, R8, R3
             (* Col8 := Col8 - Col3 *)
              Sub R8, R8, R3
              StR R0, Col0
              StR R1, Col1
              StR R4, Col4
              StR R5, Col5
              StR R7, Col7
              StR R8, Col8
            End [ 'R0', 'R1', 'R3', 'R4', 'R5', 'R7', 'R8' ];
            Col3 := R2c6 * ( Col2 + Col6 );
            Col6 := Col3 + Const7 * Col6;
            Col2 := Col3 + Const8 * Col2;
            Asm
              LdR R0, Col0
              LdR R1, Col1
              LdR R2, Col2
              LdR R3, Col3
              LdR R4, Col4
              LdR R5, Col5
              LdR R6, Col6
              LdR R7, Col7
              LdR R8, Col8
             (* Col3 := Col7 + Col2 *)
              Add R3, R7, R2
             (* Col7 := Col7 - Col2 *)
              Sub R7, R7, R2
             (* Col2 := Col0 + Col6 *)
              Add R2, R0, R6
             (* Col0 := Col0 - Col6 *)
              Sub R0, R0, R6
             (* Col1 := Arithmetic_Shift_Right( Col1, 6 ) *)
              ASR R1, R1, #6
             (* Col4 := Arithmetic_Shift_Right( Col4, 6 ) *)
              ASR R4, R4, #6
             (* Col5 := Arithmetic_Shift_Right( Col5, 6 ) *)
              ASR R5, R5, #6
             (* Col8 := Arithmetic_Shift_Right( Col8, 6 ) *)
              ASR R8, R8, #6
              StR R0, Col0
              StR R1, Col1
              StR R2, Col2
              StR R3, Col3
              StR R4, Col4
              StR R5, Col5
              StR R7, Col7
              StR R8, Col8
            End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
            Col6 := C3 * ( Col4 + Col5 );
            Col5 := ( Col6 + Const3 * Col5 );
            Col4 := ( Col6 + Const4 * Col4 );
            Col6 := C1 * ( Col1 + Col8 );
            Col1 := ( Col6 + Const5 * Col1 );
            Col8 := ( Col6 + Const6 * Col8 );
            Asm
             (* Inc( Col0, 1024 ) *)
              LdR R0, Col0
             (* Inc( Col2, 1024 ) *)
              LdR R2, Col2
             (* Inc( Col3, 1024 ) *)
              LdR R3, Col3
             (* Inc( Col7, 1024 ) *)
              LdR R7, Col7
              Add R0, R0, #1024
              Add R2, R2, #1024
              Add R3, R3, #1024
              Add R7, R7, #1024
              StR R0, Col0
              StR R2, Col2
              StR R3, Col3
              StR R7, Col7
            End [ 'R0', 'R2', 'R3', 'R7' ];
           {$Else}
           {$IfDef Arm64}
            Asm
              LdR W0, Col0
              LdR W1, Col1
              LdR W3, Col3
              LdR W4, Col4
              LdR W5, Col5
              LdR W7, Col7
              LdR W8, Col8
             (* Col8 := Col1 + Col7 *)
              Add W8, W1, W7
             (* Col1 := Col1 - Col7 *)
              Sub W1, W1, W7
             (* Col7 := Col0 + Col4 *)
              Add W7, W0, W4
             (* Col0 := Col0 - Col4 *)
              Sub W0, W0, W4
             (* Col4 := Col1 + Col5 *)
              Add W4, W1, W5
             (* Col1 := Col1 - Col5 *)
              Sub W1, W1, W5
             (* Col5 := Col8 + Col3 *)
              Add W5, W8, W3
             (* Col8 := Col8 - Col3 *)
              Sub W8, W8, W3
              StR W0, Col0
              StR W1, Col1
              StR W4, Col4
              StR W5, Col5
              StR W7, Col7
              StR W8, Col8
            End [ 'W0', 'W1', 'W3', 'W4', 'W5', 'W7', 'W8' ];
            Col3 := R2c6 * ( Col2 + Col6 );
            Col6 := Col3 + Const7 * Col6;
            Col2 := Col3 + Const8 * Col2;
            Asm
              LdR W0, Col0
              LdR W1, Col1
              LdR W2, Col2
              LdR W3, Col3
              LdR W4, Col4
              LdR W5, Col5
              LdR W6, Col6
              LdR W7, Col7
              LdR W8, Col8
             (* Col3 := Col7 + Col2 *)
              Add W3, W7, W2
             (* Col7 := Col7 - Col2 *)
              Sub W7, W7, W2
             (* Col2 := Col0 + Col6 *)
              Add W2, W0, W6
             (* Col0 := Col0 - Col6 *)
              Sub W0, W0, W6
             (* Col1 := Arithmetic_Shift_Right( Col1, 6 ) *)
              ASR W1, W1, #6
             (* Col4 := Arithmetic_Shift_Right( Col4, 6 ) *)
              ASR W4, W4, #6
             (* Col5 := Arithmetic_Shift_Right( Col5, 6 ) *)
              ASR W5, W5, #6
             (* Col8 := Arithmetic_Shift_Right( Col8, 6 ) *)
              ASR W8, W8, #6
              StR W0, Col0
              StR W1, Col1
              StR W2, Col2
              StR W3, Col3
              StR W4, Col4
              StR W5, Col5
              StR W7, Col7
              StR W8, Col8
            End [ 'W0', 'W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8' ];
            Col6 := C3 * ( Col4 + Col5 );
            Col5 := ( Col6 + Const3 * Col5 );
            Col4 := ( Col6 + Const4 * Col4 );
            Col6 := C1 * ( Col1 + Col8 );
            Col1 := ( Col6 + Const5 * Col1 );
            Col8 := ( Col6 + Const6 * Col8 );
            Asm
             (* Inc( Col0, 1024 ) *)
              LdR W0, Col0
             (* Inc( Col2, 1024 ) *)
              LdR W2, Col2
             (* Inc( Col3, 1024 ) *)
              LdR W3, Col3
             (* Inc( Col7, 1024 ) *)
              LdR W7, Col7
              Add W0, W0, #1024
              Add W2, W2, #1024
              Add W3, W3, #1024
              Add W7, W7, #1024
              StR W0, Col0
              StR W2, Col2
              StR W3, Col3
              StR W7, Col7
            End [ 'W0', 'W2', 'W3', 'W7' ];
           {$Else}
            Col8 := Col1 + Col7;
            Col1 := Col1 - Col7;
           { Stage 3 }
            Col7 := Col0 + Col4;
            Col0 := Col0 - Col4;
            Col4 := Col1 + Col5;
            Col1 := Col1 - Col5;
            Col5 := Col8 + Col3;
            Col8 := Col8 - Col3;
            Col3 := R2c6 * ( Col2 + Col6 );
            Col6 := Col3 + Const7 * Col6;
            Col2 := Col3 + Const8 * Col2;
           { Stage 2 }
            Col3 := Col7 + Col2;
            Col7 := Col7 - Col2;
            Col2 := Col0 + Col6;
            Col0 := Col0 - Col6;
            Col4 := Arithmetic_Shift_Right( Col4, 6 );
            Col5 := Arithmetic_Shift_Right( Col5, 6 );
            Col1 := Arithmetic_Shift_Right( Col1, 6 );
            Col8 := Arithmetic_Shift_Right( Col8, 6 );
            Col6 := C3 * ( Col4 + Col5 );
            Col5 := ( Col6 + Const3 * Col5 );
            Col4 := ( Col6 + Const4 * Col4 );
            Col6 := C1 * ( Col1 + Col8 );
            Col1 := ( Col6 + Const5 * Col1 );
            Col8 := ( Col6 + Const6 * Col8 );
           { Stage 1 }
            Inc( Col7, 1024 );
            Inc( Col2, 1024 );
            Inc( Col0, 1024 );
            Inc( Col3, 1024 );
           {$EndIf} {Arm64}
           {$EndIf} {Arm32}
           {$EndIf} {Intel32}
           {$EndIf} {AMD64}
            Matrix[ I, 0 ] := Arithmetic_Shift_Right( Col3 + Col4, 11 );
            Matrix[ I, 1 ] := Arithmetic_Shift_Right( Col2 + Col8, 11 );
            Matrix[ I, 2 ] := Arithmetic_Shift_Right( Col0 + Col1, 11 );
            Matrix[ I, 3 ] := Arithmetic_Shift_Right( Col7 + Col5, 11 );
            Matrix[ I, 4 ] := Arithmetic_Shift_Right( Col7 - Col5, 11 );
            Matrix[ I, 5 ] := Arithmetic_Shift_Right( Col0 - Col1, 11 );
            Matrix[ I, 6 ] := Arithmetic_Shift_Right( Col2 - Col8, 11 );
            Matrix[ I, 7 ] := Arithmetic_Shift_Right( Col3 - Col4, 11 );
          End;
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'FCT_IDCT finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Write Vector.

    This procedure writes out the vector
    to the trace file.

***************************************)

    Procedure Write_Vector( Var The_Vector: Vector_Array_Type );
      Var
        Indexer: Integer_Type;
        Output_String: String;
      Begin
       {$IfDef TraceAll}
        TWriteLn( Trace_File, 'Write_Vector starting' );
        Output_String := '';
        For Indexer := 0 to 63 do
          Begin
            Output_String := Output_String + ' ' + ToStr( The_Vector[ Indexer ] );
            If Indexer in Breaks
              then
                Begin
                  TWriteLn( Trace_File, Output_String );
                  Output_String := '';
                End;
          End;
        TWriteLn( Trace_File, 'Write_Vector finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Write Quantization table.

    This procedure writes a quantization
    table out to the trace file.

***************************************)

    Procedure Write_Quantization_Table( Var Table: Quantization_Table );
      Const
        Title = 'Write_Quantization_Table';
      Var
        Indexer: Integer_Type;
        Output_String: String;
      Begin
       {$IfDef TraceAll}
        TWriteLn( Trace_File, Title + ' starting' );
        Output_String := '';
        For Indexer := 0 to 63 do
          Begin
            Output_String := Output_String + ' ' + ToStr( Table[ Indexer ] );
            If Indexer in Breaks
              then
                Begin
                  TWriteLn( Trace_File, Output_String );
                  Output_String := '';
                End;
          End;
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfDef Threads}
{----------------------------------------------------------------------------}

(***************************************

  Function:  Unified thread task.

    This thread function initializes the
    sample stream.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Unified_Thread_Task( Data: Pointer ): LongInt; far;
      Const
        Title = 'Unified_Thread_Task';
      Var
        My_Structure: Thread_Pass_Data_Type absolute Data;
        My_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'UnifiedThread' );
       {$IfDef TraceAll}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Data = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Parameter is nil!', Invalid_Pointer );
             {$EndIf}
              Unified_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is uninitialize!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Pass structure not initialized', Invalid_Pointer );
             {$EndIf}
              Unified_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info^.Identity <> Identifier
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Passed parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Invalid Structure!', Invalid_Structure );
             {$EndIf}
              Unified_Thread_Task := Invalid_Structure;
              Exit;
            End;
       { Initialize variables }
        My_Result := 0;
       { Start work }
        Try
          With My_Structure^ do
            My_Result := Info^.Initialize_Samples( Samples );
        Except
         {$IfDef SpeedPascal}
          On EGPFault do
            Raise;
          On EPageFault do
            Raise;
          On EStackFault do
            Raise;
         {$Else}
          On EAccessViolation do
            Raise;
          On EStackOverflow do
            Raise;
         {$EndIf} {SP}
          else
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ': exception occured!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Exception occured!', Exception_Occured );
             {$EndIf}
              My_Result := Exception_Occured;
              Raise;
            End;
        End;
       { Dispose of the memory }
        Memory_Lock;
        Dispose( My_Structure );
        Memory_Unlock;
       { Set return code }
        Unified_Thread_Task := My_Result;
       {$IfDef TraceAll}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Y thread task.

    This thread function performs the
    processing of the Y elements of the
    image.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Y_Thread_Task( Data: Pointer ): LongInt; Far;
      Const
        Title = 'Y_Thread_Task';
      Var
        My_Structure: Thread_Pass_Data_Type absolute Data;
        My_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'YTaskThread' );
       {$IfDef TraceAll}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Set default return code }
        Y_Thread_Task := 0;
       { Check for valid parameter }
        If Data = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Parameter is nil!', Invalid_Pointer );
             {$EndIf}
              Y_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is uninitialize!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Pass structure not initialized', Invalid_Pointer );
             {$EndIf}
              Y_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info^.Identity <> Identifier
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Passed parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Invalid Structure!', Invalid_Structure );
             {$EndIf}
              Y_Thread_Task := Invalid_Structure;
              Exit;
            End;
        Try
         { Start work }
          If Write_Y
            then
              With My_Structure^ do
                My_Result := Info^.Decode_Y_Samples( Component_Index );
          If My_Result <> 0
            then
              Y_Thread_Task := My_Result;
        Except
         {$IfDef SpeedPascal}
          On EGPFault do
            Raise;
          On EPageFault do
            Raise;
          On EStackFault do
            Raise;
         {$Else}
          On EAccessViolation do
            Raise;
          On EStackOverflow do
            Raise;
         {$EndIf} {SP}
          else
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ': exception occured!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Exception occured', Exception_Occured );
             {$EndIf}
              Y_Thread_Task := Exception_Occured;
              Raise;
            End;
        End;
       { Dispose of the memory }
        Memory_Lock;
        Dispose( My_Structure );
        Memory_Unlock;
       {$IfDef TraceAll}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Cb thread task.

    This thread function performs the
    processing of the Cb elements of the
    image.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Cb_Thread_Task( Data: Pointer ): LongInt; Far;
      Const
        Title = 'Cb_Thread_Task';
      Var
        My_Structure: Thread_Pass_Data_Type absolute Data;
        My_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'CbTaskThread' );
       {$IfDef TraceAll}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Inititialize the return code }
        Cb_Thread_Task := 0;
       { Check for valid parameter }
        If Data = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Parameter is nil!', Invalid_Pointer );
             {$EndIf}
              Cb_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is uninitialize!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Pass structure not initialized', Invalid_Pointer );
             {$EndIf}
              Cb_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info^.Identity <> Identifier
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Passed parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Invalid Structure!', Invalid_Structure );
             {$EndIf}
              Cb_Thread_Task := Invalid_Structure;
              Exit;
            End;
        Try
         { Start work }
          If Write_Cb
            then
              With My_Structure^ do
                My_Result := Info^.Decode_Cb_Samples( Component_Index );
          If My_Result <> 0
            then
              Cb_Thread_Task := My_Result;
        Except
         {$IfDef SpeedPascal}
          On EGPFault do
            Raise;
          On EPageFault do
            Raise;
          On EStackFault do
            Raise;
         {$Else}
          On EAccessViolation do
            Raise;
          On EStackOverflow do
            Raise;
         {$EndIf} {SP}
          else
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ': exception occured!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Exception occured', Exception_Occured );
             {$EndIf}
              Cb_Thread_Task := Exception_Occured;
              Raise;
            End;
        End;
       { Dispose of the memory }
        Memory_Lock;
        Dispose( My_Structure );
        Memory_Unlock;
       {$IfDef TraceAll}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Cr thread task.

    This thread function performs the
    processing of the Cr elements of the
    image.  It returns zero if success-
    ful, otherwise an error code.

***************************************)

    Function Cr_Thread_Task( Data: Pointer ): LongInt; Far;
      Const
        Title = 'Cr_Thread_Task';
      Var
        My_Structure: Thread_Pass_Data_Type absolute Data;
        My_Result: LongInt;
      Begin
        My_Result := Register_Thread_Name( 'CrTaskThread' );
       {$IfDef TraceAll}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       { Inititialize the return code }
        Cr_Thread_Task := 0;
       { Check for valid parameter }
        If Data = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Parameter is nil!', Invalid_Pointer );
             {$EndIf}
              Cr_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info = Nil
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Parameter is uninitialize!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Pass structure not initialized', Invalid_Pointer );
             {$EndIf}
              Cr_Thread_Task := Invalid_Pointer;
              Exit;
            End;
        If My_Structure^.Info^.Identity <> Identifier
          then
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ' exiting, Passed parameter is invalid!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Invalid Structure!', Invalid_Structure );
             {$EndIf}
              Cr_Thread_Task := Invalid_Structure;
              Exit;
            End;
        Try
         { Start work }
          If Write_Cr
            then
              With My_Structure^ do
                My_Result := Info^.Decode_Cr_Samples( Component_Index );
          If My_Result <> 0
            then
              Cr_Thread_Task := My_Result;
        Except
         {$IfDef SpeedPascal}
          On EGPFault do
            Raise;
          On EPageFault do
            Raise;
          On EStackFault do
            Raise;
         {$Else}
          On EAccessViolation do
            Raise;
          On EStackOverflow do
            Raise;
         {$EndIf} {SP}
          else
            Begin
             {$IfDef TraceAll}
              TWriteLn( Trace_File, Title + ': exception occured!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Exception occured', Exception_Occured );
             {$EndIf}
              Cr_Thread_Task := Exception_Occured;
              Raise;
            End;
        End;
       { Dispose of the memory }
        Memory_Lock;
        Dispose( My_Structure );
        Memory_Unlock;
       {$IfDef TraceAll}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$EndIf} {Threads}
{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  My input stream type - Start up.

    This method sets up the input stream but with
    the modifications needed to handle the JPEG
    input stream.  That is, watching the bytes
    read in to determine when a Reset code comes
    through the pipeline.  My_Result will return
    as zero if successful, otherwise an error
    code.

*************************************************)

    Constructor My_Input_Stream_Type.Start_Up( Var Source: File; Big_Endian: Boolean; Var My_Result: Integer_Type );
      Const
        Title = 'My_Input_Stream_Type.Start_Up';
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Start the object core }
        Input_Stream_Type.Initialize( Source, Big_Endian, My_Result );
       { Initialize structure variables }
        Current_Byte_Save := 0;
        Previous_Byte_Save := 0;
        Found_EOI := False;
        Skip_FF00 := False;
        Must_Restart := False;
        Expected_Check := 0;
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  My input stream type. Get next byte.

    This method overrides the default method used
    for reading the next byte.  This overriden
    method will watch out for reset markers in the
    data stream ( only when Skip_FF00 is set) and
    signal through the Must_Restart boolean value
    when one is encountered.  It must also look
    out for the $FF00 byte markers as per the JPEG
    specifications and replace them with $FF. This
    function returns zero if successful, otherwise
    an error code.

*************************************************)

    Function My_Input_Stream_Type.Get_Next_Byte: Integer_Type;
      Const
        Title = 'My_Input_Stream_Type.Get_Next_Byte';
      Var
        My_Result: Integer_Type;
        Current_Check: Byte;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize elements }
        Must_Restart := False;
        Previous_Byte_Save := Current_Byte_Save;
       { Read in the next byte }
        My_Result := Input_Stream_Type.Get_Next_Byte;
       { Let's check for file markers }
        If ( My_Result = 0 ) and ( Previous_Byte_Save = $FF ) and Skip_FF00
          then
            Begin
             { Determine the type of file marker }
              Case Current_Byte of
                $00:
                  Begin
                   { This signals that we merely accept the next byte whatever it is }
                   {$IfDef Trace2}
                    TWriteLn( Trace_File, Title + ': Found $FF00, replacing with $FF' );
                   {$EndIf}
                    My_Result := Input_Stream_Type.Get_Next_Byte;
                  End;
                RST0 .. RST7:
                  Begin
                   { this signals a restart }
                   {$IfDef Trace2}
                    TWriteLn( Trace_File, Title + ': Found Restart?, Signaling Restart' );
                   {$EndIf}
                    Must_Restart := True;
                   { Let's check the restart value }
                    Current_Check := Current_Byte and $7;
                    If Current_Check <> Expected_Check
                      then
                        Begin
                         {$IfDef TraceAll}
                          TWriteLn( Trace_File, Title + ': Restart out of sync!!!!!!!!!!!!!!!!!' );
                         {$EndIf}
                        End;
                   { Set up the next expected check value }
                    Expected_Check := Succ( Current_Check ) and $7;
                   { Read in the next value }
                    My_Result := Input_Stream_Type.Get_Next_Byte;
                  End;
                EOI:
                  Begin
                   { This signals the end of the image }
                   {$IfDef Trace2}
                    TWriteLn( Trace_File, Title + ': Found EOI, Sending signal' );
                   {$EndIf}
                    Found_EOI := True;
                    My_Result := Input_Stream_Type.Get_Next_Byte;
                  End;
              End; {case}
            End;
       { Set the new byte }
        Current_Byte_Save := Current_Byte;
       { Set the return code }
        Get_Next_Byte := My_Result;
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  My input stream type - Read bits.

    This function inputs the requested amount of
    bits from the input stream, returning them in
    the lower part of the long integer.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function My_Input_Stream_Type.Read_Bits( Var Hold: LongInt; Bits_To_Read: Byte ): Integer_Type;
      Const
        Title = 'My_Input_Stream_Type.Read_Bits';
      Var
        Get_The_Bit: LongInt;
        My_Result: Integer_Type;
        Count: Word_Type;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialze the result }
        Hold := 0;
       { Check that the parameter is in range }
        If Bits_To_Read > 32
          then
            Begin
             {$IfDef Trace2}
              TWriteLn( Trace_File, Title + ' exiting, Bits_To_Read is out of range' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJPGCr.' + Title + ': Bits_To_Read out of range', Out_Of_Range );
             {$EndIf}
              Read_Bits := Out_Of_Range;
              Exit;
            End;
       { Lock the structure }
        My_Result := Reserve_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace2}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJPGCr.' + Title + ': Reserve_Fast error', My_Result );
             {$EndIf}
              Read_Bits := My_Result;
              Exit;
            End;
       { Exit if the object is invalid }
        If File_Pointer = Nil
          then
            Begin
             {$IfDef Trace2}
              TWriteLn( Trace_File, Title + ': File_Pointer is nil!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJPGCr.' + Title + ': File_Pointer error', Invalid_Pointer );
             {$EndIf}
              Read_Bits := Invalid_Pointer;
              My_Result := Release_Fast;
              Exit;
            End;
       { Exit if we hit the end of image }
        If Found_EOI
          then
            Begin
             {$IfDef Trace2}
              TWriteLn( Trace_File, Title + ': At End of image' );
             {$EndIf}
              Read_Bits := Found_End;
              My_Result := Release_Fast;
              Exit;
            End;
       { We're going to use a loop for the read }
        For Count := 1 to Bits_To_Read do
          Begin
           { If no bits left, we're going to have to read in a new byte }
            If Current_Bit_Pointer = 0
              then
                Begin
                 { Read in a new byte }
                  My_Result := Get_Next_Byte;
                 { Check for errors }
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace2}
                        TWriteLnInt( Trace_File, Title + ': Get_Next_Byte error', My_Result );
                       {$EndIf}
                        Read_Bits := My_Result;
                        My_Result := Release_Fast;
                        Exit;
                      End;
                 { Reset the bit pointer }
                  Current_Bit_Pointer := 8;
                 {$IfDef Trace2}
                  TWriteLnInt( Trace_File, Title + '--- Next byte is ', Current_Byte );
                 {$EndIf}
                End;
           { Move the bit out of the buffer and into the result }
           {$IfDef AMD64}
            Asm
              ClC
              Mov RSi, Self
              Mov R8, Hold
              RCL [ RSi ].Input_Stream_Type.Current_Byte, 1
              RCL dword ptr [ R8 ], 1
              Dec [ RSi ].Input_Stream_Type.Current_Bit_Pointer
            End [ 'RSi', 'R8' ];
           {$Else}
           {$IfDef Intel32}
           {$IfDef SpeedPascal}
            Get_The_Bit := Current_Byte and $80;
            Current_Byte := Byte( Current_Byte shl 1 );
            If Get_The_Bit = 0
              then
                Hold := Hold shl 1
              else
                Hold := ( Hold shl 1 ) or $1;
           { Go around for the next bit }
            Dec( Current_Bit_Pointer );
           {$Else}
            Asm
              Push ESi
              Push EDi
              ClC
              Mov ESi, Self
              Mov EDi, Hold
              RCL [ ESi ].Input_Stream_Type.Current_Byte, 1
              RCL dword ptr [ EDi ], 1
              Dec [ ESi ].Input_Stream_Type.Current_Bit_Pointer
              Pop EDi
              Pop ESi
            End;
           {$EndIf} {SP}
           {$Else}
           {$IfDef Intel16}
            Asm
              Push Es
              Push Ds
              LEs Si, Self
              LDs Di, Hold
              ClC
              RCL [ Es:Si ].Input_Stream_Type.Current_Byte, 1
              RCL word ptr [ Ds:Di ], 1
              RCL word ptr [ Ds:Di + 2 ], 1
              Dec [ Es:Si ].Input_Stream_Type.Current_Bit_Pointer
              Pop Ds
              Pop Es
            End;
           {$Else}
           {$IfDef Arm32}
{$IfDef Old}
            Asm
              LdR R1, __Self
              LdR R2, Hold
              LdRB R3, [ R1, Input_Stream_Type.Current_Byte ]
              And R0, R3, #0x80
              LSL R3, R3, #1
              StRB R3, [ R1, Input_Stream_Type.Current_Byte ]
              Cmp R0, #0
              MovNE R0, #1
              LdR R3, [ R2 ]
              OrR R3, R0, R3, LSL #1
              LdRB R0, [ R1, Input_Stream_Type.Current_Bit_Pointer ]
              StR R3, [ R2 ]
              Sub R0, R0, #1
              StRB R0, [ R1, Input_Stream_Type.Current_Bit_Pointer ]
            End [ 'R0', 'R1', 'R2', 'R3' ];
{$Else}
Write( 'PicJpgCr-b ' );
{Untested alpha code}
            Asm
              LdR R1, __Self
              LdR R2, Hold
              LdRB R3, [ R1, Input_Stream_Type.Current_Byte ]
              LdRB R4, [ R1, Input_Stream_Type.Current_Bit_Pointer ]
              AndS R0, R3, #0x80
              LSL R3, R3, #1
              MovNE R0, #1
              StRB R3, [ R1, Input_Stream_Type.Current_Byte ]
              LdR R3, [ R2 ]
              Sub R4, R4, #1
              OrR R3, R0, R3, LSL #1
              StRB R4, [ R1, Input_Stream_Type.Current_Bit_Pointer ]
              StR R3, [ R2 ]
            End [ 'R0', 'R1', 'R2', 'R3', 'R4' ];
{$EndIf}
           {$Else}
           {$IfDef Arm64}
{revised}
            Asm
              LdR X1, __Self
              LdR X2, Hold
              LdRB W3, [ X1, Input_Stream_Type.Current_Byte ]
              LdRB W4, [ X1, Input_Stream_Type.Current_Bit_Pointer ]
              AndS W0, W3, #0x80
              LSL W3, W3, #1
              CSet W0, NE
              StRB W3, [ X1, Input_Stream_Type.Current_Byte ]
              LdR W3, [ X2 ]
              Sub W4, W4, #1
              OrR W3, W0, W3, LSL #1
              StRB W4, [ X1, Input_Stream_Type.Current_Bit_Pointer ]
              StR W3, [ X2 ]
            End [ 'X0', 'X1', 'X2', 'W3', 'W4' ];
{revised}
           {$Else}
            Get_The_Bit := Current_Byte and $80;
            Current_Byte := Byte( Current_Byte shl 1 );
            If Get_The_Bit = 0
              then
                Hold := Hold shl 1
              else
                Hold := ( Hold shl 1 ) or $1;
           { Go around for the next bit }
            Dec( Current_Bit_Pointer );
           {$EndIf} {Arm64}
           {$EndIf} {Arm32}
           {$EndIf} {Intel16}
           {$EndIf} {Intel32}
           {$EndIf} {AMD64}
          End;
       { Set the return code }
        Read_Bits := Release_Fast;
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ' finished, result is', Hold );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Huffman Map - Start.

    This method sets up the huffman map
    structure for use.

***************************************)

    Constructor Huffman_Map.Start;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, 'Huffman_Map.Start starting' );
       {$EndIf}
        FillChar( Array_Data, SizeOf( Array_Data ), #0 );
        Array_Data_Count := 0;
       {$IfDef Trace2}
        TWriteLn( Trace_File, 'Huffman_Map.Start finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Huffman Map - finish.

    This method resets the huffman map
    structure.

***************************************)

    Destructor Huffman_Map.Finish;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, 'Huffman_Map.Finish starting' );
       {$EndIf}
        FillChar( Array_Data, SizeOf( Array_Data ), #0 );
        Array_Data_Count := 0;
       {$IfDef Trace2}
        TWriteLn( Trace_File, 'Huffman_Map.Finish finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Huffman Map - Add to list.

    This method adds the given values to
    the huffman map list.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Huffman_Map.Add_To_List( Value: Byte; Code: Word; Length: Byte ): Integer_Type;
      Const
        Title = 'Huffman_Map.Add_To_List';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Array_Data_Count < Max_Huffmap_Values
          then
            Begin
              Inc( Array_Data_Count );
              Array_Data[ Array_Data_Count ].Value := Value;
              Array_Data[ Array_Data_Count ].Code := Code;
              Array_Data[ Array_Data_Count ].Length := Length;
              My_Result := 0;
            End
          else
            My_Result := Out_Of_Memory;
       { Set the return code }
        Add_To_List := My_Result;
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  Huffman Map - In List?

    This function looks for a code of
    the given length in the Huffman map
    list.  If it finds it, it returns
    true and the associated value.
    Otherwise it returns False.

***************************************)

    Function Huffman_Map.In_List( Code: Word; Length: Byte; Var Value: Byte ): Boolean;
      Const
        Title = 'Huffman_Map.In_List';
      Var
        Look_Index: Integer_Type;
       {$IfDef Faster}
        Start_Index,
        Finish_Index,
        Last_Look_Index: Integer_Type;
        Look_Code: Word;
       {$EndIf}
        Look_Length: Byte;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        In_List := False;
       {$IfDef Faster}
       { We're doing a binary search of the list since it's in the right order for it }
        Start_Index := 1;
        Finish_Index := Succ( Array_Data_Count );
        Look_Index := Array_Data_Count;
        Repeat
         { Save the last look spot }
          Last_Look_Index := Look_Index;
         { determine location between our starting index and the finishing index }
          Look_Index := ( Start_Index + Finish_Index ) div 2;
          Look_Length := Array_Data[ Look_Index ].Length;
          If Length < Look_Length
            then
              Finish_Index := Look_Index
            else
              If Length > Look_Length
                then
                  Start_Index := Look_Index
                else
                  Begin
                   { Now that we have the indexes sorted, lets look at the values }
                    Look_Code := Array_Data[ Look_Index ].Code;
                    If Code < Look_Code
                      then
                        Finish_Index := Look_Index
                      else
                        If Code > Look_Code
                          then
                            Start_Index := Look_Index
                          else
                            Begin
                             { The code is found, let's return the value }
                             {$IfDef Trace2}
                              TWriteLn( Trace_File, Title + ' exiting, result is True' );
                             {$EndIf}
                              In_List := True;
                              Value := Array_Data[ Look_Index ].Value;
                              Exit;
                            End;
                  End;
        Until ( Start_Index = Finish_Index ) or ( Last_Look_Index = Look_Index );
       {$Else}
       { We're going down from the top of the list, looking for the bit length }
        Look_Index := 1;
        Look_Length := 0;
        While ( Look_Index <= Array_Data_Count ) and ( Look_Length <= Length ) do
          Begin
            Look_Length := Array_Data[ Look_Index ].Length;
            If ( Length = Look_Length ) and ( Code = Array_Data[ Look_Index ].Code )
              then
                Begin
                 { Code is found! Return the code and value }
                  In_List := True;
                  Value := Array_Data[ Look_Index ].Value;
                 {$IfDef Trace2}
                  TWriteLn( Trace_File, Title + ' exiting, result is True' );
                 {$EndIf}
                  Exit;
                End;
            Inc( Look_Index );
          End;
       {$EndIf} {Faster}
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' finished, result is false' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Huffman Map - Print out map.

    This method goes through the map and prints
    out all the lines to the trace file.

*************************************************)

    Procedure Huffman_Map.Print_Out_Map( Table_ID: Word );
      Const
        Title = 'Huffman_Map.Print_Out_Map';
      Var
        My_Index: Word_Type;
      Begin
       {$IfDef Trace2}
        TWriteLnInt( Trace_File, Title + ' starting for table', Table_ID );
        For My_Index := 1 to Array_Data_Count do
          TWriteLn( Trace_File, Title + ': Length is ' + ToStr( Array_Data[ My_Index ].Length ) + ' Code is ' +
                    ToStr( Array_Data[ My_Index ].Code ) + ' Value is $' + ToHexStr( Array_Data[ My_Index ].Value ) );
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Update Y Sample.

    This procedure is used to update the
    Y value of the sample.

***************************************)

    Procedure Update_Y_Sample( Var Block; Var Data ); Far;
      Var
        Sample: Sample_Block_Type absolute Block;
        Y_Value: LongInt absolute Data;
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Update_Y_Sample starting' );
       {$EndIf}
        Sample.Y := Y_Value;
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Update_Y_Sample finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Update Cb Sample.

    This procedure is used to update the
    Cb value of the sample.

***************************************)

    Procedure Update_Cb_Sample( Var Block; Var Data ); Far;
      Var
        Sample: Sample_Block_Type absolute Block;
        Cb_Value: LongInt absolute Data;
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Update_Cb_Sample starting' );
       {$EndIf}
        Sample.Cb := Cb_Value;
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Update_Cb_Sample finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Update Cr Sample.

    This procedure is used to update the
    Cr value of the sample.

***************************************)

    Procedure Update_Cr_Sample( Var Block; Var Data ); Far;
      Var
        Sample: Sample_Block_Type absolute Block;
        Cr_Value: LongInt absolute Data;
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Update_Cr_Sample starting' );
       {$EndIf}
        Sample.Cr := Cr_Value;
       {$IfDef Trace3}
        TWriteLn( Trace_File, 'Update_Cr_Sample finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  JPEG Decoder - Start.

    This method sets up the decoder
    object for use.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Constructor JPEG_Decoder.Start( Var Infile: File; Var My_Result: Integer_Type );
      Const
        Title = 'JPEG_Decoder.Start';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        Phase1 := 0.0;
        Phase2 := 0.0;
        Phase3 := 0.0;
        Data := Nil;
        Data_Size := 0;
        Data_Type := 0;
        Encoding_Style := Unknown;
        Image_Width := 0;
        Image_Height := 0;
        ImageType := Img_Unknown;
        Precision := 0;
        Components := 0;
        Samples_Expected := 0;
        Max_Vertical_Sample := 0;
        Max_Horizontal_Sample := 0;
        Blocks_Processed := 0;
        Calculated_Block_Amount := 0;
        Restart_Interval := 0;
        Sample_Width := 0;
        Abandon := False;
        FillChar( Quantization_Array, SizeOf( Quantization_Array ), #0 );
        FillChar( Component_Array, SizeOf( Component_Array ), #0 );
       { Initialize the huffman map array }
        For Indexer := 0 to Pred( Max_Huffman_Maps ) do
          Huffman_Maps[ Indexer ] := Nil;
       { Initialize the layer array }
        FillChar( Layer_Info, SizeOf( Layer_Info ), #0 );
       { Set up the temporary files }
        Assign( Y_File, Generate_Unique_FileName_And_Reserve );
        Assign( Cb_File, Generate_Unique_FileName_And_Reserve );
        Assign( Cr_File, Generate_Unique_FileName_And_Reserve );
       {$IfDef UseMemory}
        Samples := Nil;
        Samples_Size := 0;
       {$Else}
        Assign( Unified_Samples, Generate_Unique_FileName_And_Reserve );
       {$EndIf}
       { Start up the input stream }
        In_File.Start_Up( Infile, False, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': In_File.Start_Up error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$IfDef Threads}
       { Set up threads for later use }
        My_Result := Thread_Creation( S_Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation( S_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Thread_Creation( Y_Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation( Y_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Thread_Creation( Cb_Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation( Cb_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
        My_Result := Thread_Creation( Cr_Thread, Thread_Stack_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Creation( Cr_Thread ) error', My_Result );
             {$EndIf}
              Exit;
            End;
       {$EndIf} {Threads}
        Identity := Identifier;
       {$IfNDef UseMemory}
       { Start the sample stream }
        Sample_Stream.Start_Up( Unified_Samples, My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Sample_Stream.Start_Up error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Sample_Stream.Start_Up error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {UseMemory}
        Sample_Elements := [];
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  JPEG Decoder - Finish.

    This method shuts down the JPEG
    decoder and frees all it's allocated
    memory.

***************************************)

    Destructor JPEG_Decoder.Finish;
      Const
        Title = 'JPEG_Decoder.Finish';
      Var
        My_Result: Integer_Type;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reset the identity variable }
        Identity := 0;
       {$IfDef Threads}
       { Release thread resources }
        My_Result := Thread_Destruction( S_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction( S_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Thread_Destruction( S_Thread ) error', My_Result );
             {$EndIf}
            End;
        My_Result := Thread_Destruction( Y_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction( Y_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Thread_Destruction( Y_Thread ) error', My_Result );
             {$EndIf}
            End;
        My_Result := Thread_Destruction( Cb_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction( Cb_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Thread_Destruction( Cb_Thread ) error', My_Result );
             {$EndIf}
            End;
        My_Result := Thread_Destruction( Cr_Thread );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Thread_Destruction( Cr_Thread ) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Thread_Destruction( Cr_Thread ) error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {Threads}
       { Release stream resources }
        In_File.Finish_No_Close;
       {$IfDef UseMemory}
        If Samples_Size <> 0
          then
            Begin
              FreeMem_Lock( Samples, Samples_Size );
              Samples := Nil;
              Samples_Size := 0;
            End;
       {$Else}
        Sample_Stream.Finish_Up;
       {$EndIf}
       { Dispose of the memory }
        If Data <> Nil
          then
            Begin
              FreeMem_Lock( Data, Data_Size );
              Data := Nil;
              Data_Size := 0;
              Data_Type := 0;
            End;
       { Dispose of all huffman maps }
        For Indexer := 0 to Pred( Max_Huffman_Maps ) do
          If Huffman_Maps[ Indexer ] <> Nil
            then
              Begin
                Huffman_Maps[ Indexer ]^.Finish;
                Memory_Lock;
                Dispose( Huffman_Maps[ Indexer ] );
                Memory_Unlock;
                Huffman_Maps[ Indexer ] := Nil;
              End;
       { Close the temp files (if open) and erase, no questions asked! }
       {$IfDef Delphi}
        Enter_Critical_Section;
       {$EndIf}
       {$I-} { Disable I/O error checking }
        Close( Y_File );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Close( Y_File ) error', My_Result );
             {$EndIf}
            End;
        Erase( Y_File );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Erase( Y_File ) error', My_Result );
             {$EndIf}
            End;
        Close( Cr_File );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Close( Cr_File ) error', My_Result );
             {$EndIf}
            End;
        Erase( Cr_File );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Erase( Cr_File ) error', My_Result );
             {$EndIf}
            End;
        Close( Cb_File );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Close( Cb_File ) error', My_Result );
             {$EndIf}
            End;
        Erase( Cb_File );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Erase( Cb_File ) error', My_Result );
             {$EndIf}
            End;
       {$IfDef UseMemory}
        If Samples <> Nil
          then
            Begin
              FreeMem_Lock( Samples, Samples_Size );
              Samples := Nil;
              Samples_Size := 0;
            End;
       {$Else}
        Close( Unified_Samples );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Close( Unified_Samples ) error', My_Result );
             {$EndIf}
            End;
        Erase( Unified_Samples );
        My_Result := IOResult;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Erase( Unified_Samples ) error', My_Result );
             {$EndIf}
            End;
       {$EndIf} {UseMemory}
       {$I+} { Enable I/O error checking }
       {$IfDef Delphi}
        Exit_Critical_Section;
       {$EndIf}
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Read huffman code.

   This function reads in the huffman code from
   the associated huffman table.  It returns
   zero if successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_Huffman_Code( Table: Word_Type; Var New_Code, New_Value: LongInt ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_Huffman_Code';
      Var
        New_Bit: LongInt;
        My_Length,
        My_Result: Integer_Type;
        Return_Value: Byte;
        Found: Boolean;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       { verify the table given is in our table array range }
        If Table >= Max_Huffman_Maps
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Table is out of range!' );
             {$EndIf}
              Read_Huffman_Code := Out_Of_Range;
              Exit;
            End;
       { Verify that the table given is actually initialized }
        If Huffman_Maps[ Table ] = Nil
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Table is uninitialized!' );
             {$EndIf}
              Read_Huffman_Code := Invalid_Pointer;
              Exit;
            End;
       { Set everything up for the loop }
        New_Code := 0;
        My_Length := 0;
        Found := False;
        Return_Value := 0;
       { Repeat until we have a valid code }
        Repeat
         { Read in the bit }
          New_Code := New_Code shl 1;
          My_Result := In_File.Read_Bits( New_Bit, 1 );
         { Check for errors }
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace1}
                TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
               {$EndIf}
                Read_Huffman_Code := My_Result;
                Exit;
              End;
         { Look for In_File's signal that we hit a restart }
          If In_File.Must_Restart
            then
              Begin
               {$IfDef Trace1}
                TWriteLn( Trace_File, Title + ': Restart hit!' );
               {$EndIf}
               { If so, set everything back to initial state }
                In_File.Must_Restart := False;
                New_Code := 0;
                My_Length := 0;
                Found := False;
                Return_Value := 0;
              End
            else
              If In_File.Found_EOI { See if we found the end of image marker }
                then
                  Begin
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ' exiting, Found End Of Image!' );
                   {$EndIf}
                    Read_Huffman_Code := Found_End;
                    Exit;
                  End
                else
                  Begin
                   { Otherwise add the new bit and look in the list for the value }
                    New_Code := New_Code or New_Bit;
                    Inc( My_Length );
                    If Huffman_Maps[ Table ]^.In_List( Word( New_Code ), My_Length, Return_Value )
                      then
                        Found := True;
                  End;
        Until Found or ( My_Length > 16 );
       { If we made it to here, either we found it or we exceeded the length }
        If Not Found
          then
            Begin
             { Verify that we exceeded the length }
              If My_Length > 16
                then
                  Begin
                   {$IfDef Trace1}
                    TWriteLnInt( Trace_File, Title + ': Length exceeded!', New_Code );
                   {$EndIf}
                    My_Result := Out_Of_Range;
                  End
                else
                  Begin
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ': Value not found!' );
                   {$EndIf}
                    My_Result := Decode_Error;
                  End;
              New_Code := 0;
            End
          else
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Huffman_Code read is $' + ToHexStr( New_Code ) + ' aka x' +
                        ToBinStr( New_Code ) + ' Which returns $' + ToHexStr( Return_Value ) );
             {$EndIf}
              My_Result := 0;
              New_Value := Return_Value;
            End;
       { Set the return value }
        Read_Huffman_Code := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read JPEG Block.

    This method attempts to read in a JPEG
    block info the data array.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_JPEG_Block: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_JPEG_Block';
      Var
        My_Result: Integer_Type;
        Block_Size: Word;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_JPEG_Block := 0;
       { Read in the block length }
        My_Result := In_File.Read_Word( Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Read_Word error', My_Result );
             {$EndIf}
              Read_JPEG_Block := My_Result;
              Exit;
            End;
       { Check the buffer }
        If Data = Nil
          then
            Begin
             { Allocate memory to hold the block data }
              Data_Size := Block_Size;
             { Attempt the memory allocation }
              If Data_Size <= BlockAvail
                then
                  GetMem_Lock( Data, Data_Size );
              If Data = Nil
                then
                  Data_Size := 0;
            End
          else
            If Data_Size < Block_Size
              then
                Begin
                 { Dispose of the small memory block and get a bigger one }
                  FreeMem_Lock( Data, Data_Size );
                  Data := Nil;
                  Data_Size := Block_Size;
                 { Attempt the larger memory block allocation }
                  If Data_Size <= BlockAvail
                    then
                      GetMem_Lock( Data, Data_Size );
                  If Data = Nil
                    then
                      Data_Size := 0;
                End;
       { Exit if we don't have memory allocated }
        If Data = Nil
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Out of memory!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Read_JPEG_Block := Out_Of_Memory;
              Exit;
            End;
       { Reduce block size by the amount of the length indicator }
        Dec( Block_Size, SizeOf( Block_Size ) );
        If Block_Size > Data_Size
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Block_Size is invalid!' );
             {$EndIf}
              Read_JPEG_Block := Invalid_Structure;
              Exit;
            End;
       {$IfDef Debug}
        FillChar( Data^, Data_Size, #0 );
       {$EndIf}
       { Read the data into the memory }
        My_Result := In_File.Read_Block( Data^, Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Read_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Read_Block error', My_Result );
             {$EndIf}
              Read_JPEG_Block := My_Result;
            End;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Decode JPEG block.

    This function attempts to decode the jpeg
    block.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function JPEG_Decoder.Decode_JPEG_Block: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Decode_JPEG_Block';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        Case Data_Type of
          APP0,
          COM,
          DHT,
          DQT,
          SOS,
          SOF0,
          SOF2: { These should already be processed! }
            My_Result := Internal_Error;
          DRI:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Define restart interval block' );
             {$EndIf}
            End;
          APP1:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 1' );
             {$EndIf}
            End;
          APP2:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 2' );
             {$EndIf}
            End;
          APP3:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 3' );
             {$EndIf}
            End;
          APP4:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 4' );
             {$EndIf}
            End;
          APP5:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 5' );
             {$EndIf}
            End;
          APP6:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 6' );
             {$EndIf}
            End;
          APP7:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 7' );
             {$EndIf}
            End;
          APP8:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 8' );
             {$EndIf}
            End;
          APP9:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 9' );
             {$EndIf}
            End;
          APP10:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 10' );
             {$EndIf}
            End;
          APP11:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 11' );
             {$EndIf}
            End;
          APP12:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 12' );
             {$EndIf}
            End;
          APP13:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 13' );
             {$EndIf}
            End;
          APP14:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 14' );
             {$EndIf}
            End;
          APP15:
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Application Segment 15' );
             {$EndIf}
            End;
          else
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Unknown block type', Data_Type );
             {$EndIf}
            End;
        End; {case}
       { Set the return code }
        Decode_JPEG_Block := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read JPEG Thumbnail.

    This function merely reads past the thumbnail
    image, but it may be overridden if the
    descendent object want's to retreive the
    thumbnail.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_JPEG_Thumbnail( Width, Height: Byte; Var Size: Integer_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_JPEG_Thumbnail';
      Var
        My_Result: Integer_Type;
        My_Data: Byte;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Size would normally be Width * Height * 3 }
        My_Result := 0;
        While ( Size > 0 ) and ( My_Result = 0 ) do
          Begin
            My_Result := In_File.Read_Byte( My_Data );
            Dec( Size );
          End;
       { Set the return value }
        Read_JPEG_Thumbnail := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read DHT block.

    This function reads and decodes a DHT block
    from the input file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_DHT_Block: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_DHT_Block';
      Var
        Code,
        Block_Count: LongInt;
        Indexer,
        My_Result: Integer_Type;
        J,
        Code_Sum,
        Sum_Check,
        My_Block_Size: Word;
        Got_Byte,
        Table_ID: Byte;
        Code_Counts: Array[ 0 .. 15 ] of Byte;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read the size block }
        My_Result := In_File.Read_Word( My_Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( My_Block_Size ) error', My_Result );
             {$EndIf}
              Read_DHT_Block := My_Result;
              Exit;
            End;
        Dec( My_Block_Size, 2 );
       { Do a prelimininary block size check }
        If My_Block_Size < 17
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Block size too small!' );
             {$EndIf}
              Read_DHT_Block := Invalid_Structure;
              Exit;
            End;
        Block_Count := My_Block_Size;
       { Since there can be more than one table per block...}
        Repeat
         { Get the table ID }
          My_Result := In_File.Read_Byte( Table_ID );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace1}
                TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Table_ID ) error', My_Result );
               {$EndIf}
                Read_DHT_Block := My_Result;
                Exit;
              End;
         { We're counting the bytes }
          Dec( Block_Count );
         { Check the range of the Table ID }
          If not ( Table_ID in [ 0 .. 31 ] )
            then
              Begin
               {$IfDef Trace1}
                TWriteLn( Trace_File, Title + ' exiting, Table_ID out of range!' );
               {$EndIf}
                Read_DHT_Block := Out_Of_Range;
                Exit;
              End;
         { See if the huffman map is already used }
          If Huffman_Maps[ Table_ID ] <> Nil
            then
              Begin
               {$IfDef Trace1}
                TWriteLn( Trace_File, Title + ' exiting, Table_ID already taken!' );
               {$EndIf}
                Read_DHT_Block := Out_Of_Range;
                Exit;
              End;
         {$IfDef Trace1}
          TWriteLnInt( Trace_File, Title + ': Starting read for map:', Table_ID );
         {$EndIf}
         { Read the code length counts and sum up at the same time }
          Code_Sum := 0;
          For Indexer := 0 to 15 do
            Begin
              My_Result := In_File.Read_Byte( Got_Byte );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace1}
                    TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Got_Byte ) error', My_Result );
                   {$EndIf}
                    Read_DHT_Block := My_Result;
                    Exit;
                  End;
             { Update the block counter }
              Dec( Block_Count );
             { Put the byte in the list }
              Code_Counts[ Indexer ] := Got_Byte;
             { Add the byte to the sum }
              Inc( Code_Sum, Got_Byte );
            End;
         { Check to see if we blew past the end of the block }
          If Block_Count <= 0
            then
              Begin
               {$IfDef Trace1}
                TWriteLn( Trace_File, Title + ' exiting, Past end of block!' );
               {$EndIf}
                Read_DHT_Block := Out_Of_Range;
                Exit;
              End;
         { Check to verify the data }
          If Code_Sum > 256
            then
              Begin
               {$IfDef Trace1}
                TWriteLnInt( Trace_File, Title + ' exiting, Count verification error!', Code_Sum );
               {$EndIf}
                Read_DHT_Block := Invalid_Format;
                Exit;
              End;
         { Initialize base code }
          Code := 0;
         { Allocate a new huffman map }
          Memory_Lock;
          New( Huffman_Maps[ Table_ID ] );
          Memory_Unlock;
          If Huffman_Maps[ Table_ID ] = Nil
            then
              Begin
               {$IfDef Trace1}
                TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
               {$EndIf}
                Read_DHT_Block := Out_Of_Memory;
                Exit;
              End;
         { Initialize the new table map }
          Huffman_Maps[ Table_ID ]^.Start;
         { Here's where we build the huffman map from the file data }
          My_Result := 0;
          Sum_Check := 0;
          Indexer := 0;
          While ( Indexer < 16 ) and ( My_Result = 0 ) do
            Begin
              J := 0;
              While ( J < Code_Counts[ Indexer ] ) and ( My_Result = 0 ) do
                Begin
                 { Read in the byte }
                  My_Result := In_File.Read_Byte( Got_Byte );
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace1}
                        TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte error', My_Result );
                       {$EndIf}
                        Read_DHT_Block := My_Result;
                        Exit;
                      End;
                 { Update the block count }
                  Dec( Block_Count );
                 { Put the data in the table }
                  My_Result := Huffman_Maps[ Table_ID ]^.Add_To_List( Got_Byte, Code, Succ( Indexer ) );
                  Inc( Sum_Check );
                  Inc( Code );
                  Inc( J );
                End;
              Code := Code shl 1;
              Inc( Indexer );
            End;
         { These two values will be identical if the read is right, otherwise something is wrong! }
          If Sum_Check <> Code_Sum
            then
              Begin
               {$IfDef Trace1}
                TWriteLnInt( Trace_File, Title + ': Sum_Check is:', Sum_Check );
                TWriteLnInt( Trace_File, Title + ': Code_Sum is:', Code_Sum );
                TWriteLn( Trace_File, Title + ' exiting, Sum_Check is not right!' );
               {$EndIf}
                Read_DHT_Block := Out_Of_Range;
                Exit;
              End;
         {$IfDef Debug}
         { Print out the huffman map that we just read in }
          If My_Result = 0
            then
              Huffman_Maps[ Table_ID ]^.Print_Out_Map( Table_ID );
         {$EndIf}
       { Check if there's another table possible in this block }
        Until ( Block_Count < 17 ) or ( My_Result <> 0 );
       { If the block count is not zero, something is off }
        If ( Block_Count <> 0 ) and ( My_Result = 0 )
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Error, Block_Count is', Block_Count );
             {$EndIf}
              My_Result := Invalid_Format;
            End;
       { Set the return code }
        Read_DHT_Block := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read SOF 0 block.

    This function reads and decodes a SOF 0 block
    from the input file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_SOF0_Block: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_SOF0_Block';
      Var
        Block_Count: LongInt;
        My_Result: Integer_Type;
        My_Block_Size,
        Component_Size: Word;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Read_SOF0_Block := 0;
       { Read the block size }
        My_Result := In_File.Read_Word( My_Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( My_Block_Size ) error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
       { Set the block count and adjust }
        Block_Count := My_Block_Size - 2;
        If Block_Count < 6
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, invalid block size', My_Block_Size );
             {$EndIf}
              Read_SOF0_Block := Invalid_Format;
              Exit;
            End;
       { Read the precision byte }
        My_Result := In_File.Read_Byte( Precision );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Precision ) error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
       { Adjust for the precision byte }
        Dec( Block_Count );
       { Check for valid precision value }
        If not ( Precision in [ 8, 12, 16 ] )
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Precision not supported', Precision );
             {$EndIf}
              Read_SOF0_Block := Unsupported_Format;
              Exit;
            End;
       { Get the actual image height }
        My_Result := In_File.Read_Word( Image_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( Image_Height ) error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
       { Make sure it's valid }
        If Image_Height = 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Image_Height size error!' );
             {$EndIf}
              Read_SOF0_Block := Out_Of_Range;
              Exit;
            End;
       { Adjust the count }
        Dec( Block_Count, 2 );
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Image height is', Image_Height );
       {$EndIf}
       { Get the actual image width }
        My_Result := In_File.Read_Word( Image_Width );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( Image_Width ) error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
       { Make sure it's valid too }
        If Image_Width = 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Image_Width size error!' );
             {$EndIf}
              Read_SOF0_Block := Out_Of_Range;
              Exit;
            End;
       { Adjust the count }
        Dec( Block_Count, 2 );
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Image width is', Image_Width );
       {$EndIf}
       { Attempt to allocate memory for the image }
        My_Result := Allocate_Image( Image_Width, Image_Height );
       { If we can't get memory, we're finished!  No use in continuing }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Image error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
       { Calculate the dimensions in necessary blocks }
        Width_Blocks := ( Image_Width + 7 ) div 8;
        Height_Blocks := ( Image_Height + 7 ) div 8;
       { Calculate the number of samples we must expect }
        Samples_Expected := Width_Blocks; { This line forces Turbo Pascal to use 32 bit math for the calculations }
        Samples_Expected := ( Samples_Expected * Height_Blocks ) * 64;
       { Calculate the width used for holding the samples }
        Sample_Width := Width_Blocks * 8;
       { Let's start initializing the Unified_Samples file now }
        My_Result := Start_Unified_Initialize( Samples_Expected );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Start_Unified_Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Start_Unified_Initialize error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
       { Finally read in the image component amount - Usually 1 for B/W, 3 for color }
        My_Result := In_File.Read_Byte( Components );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Components) error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
       { Adjust the count }
        Dec( Block_Count, 1 );
       { Make sure we have enough array space to handle the components }
        If Components > Max_Components
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Too many components!' );
             {$EndIf}
              Read_SOF0_Block := Unsupported_Format;
              Exit;
            End;
       { Calculate the size of the required array }
        Component_Size := Components;
        Component_Size := Component_Size * SizeOf( Component_Structure );
       { The size of the array should match the amount of bytes left in the block }
        If Block_Count <> Component_Size
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Block size mismatch!' );
             {$EndIf}
              Read_SOF0_Block := Out_Of_Range;
              Exit;
            End;
       { Now we read in the component values }
        My_Result := In_File.Read_Block( Component_Array, Component_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Block error', My_Result );
             {$EndIf}
              Read_SOF0_Block := My_Result;
              Exit;
            End;
        My_Result := Get_Max_Sampling_Factor;
       { And return the error code }
        Read_SOF0_Block := My_Result;
       { Set the image type }
        ImageType := BaseLine_DCT;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  JPEG Decoder - Get maximum sampling factor.

    This function goes through the list and returns the
    maximum sampling factors for both the vertical and
    horizontal samples.

***********************************************************)

    Function JPEG_Decoder.Get_Max_Sampling_Factor: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Get_Max_Sampling_Factor';
      Var
        Indexer: Word_Type;
        Min_Vertical_Sample,
        Min_Horizontal_Sample: Byte;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Components < 1
          then
            Get_Max_Sampling_Factor := Out_Of_Range
          else
            Begin
             { Initialize these because we're looking for smaller values }
              Min_Vertical_Sample := 255;
              Min_Horizontal_Sample := 255;
             { Look through all the components for the minimum values }
              For Indexer := 1 to Components do
                With Component_Array[ Indexer ], Layer_Info[ Indexer ] do
                  Begin
                   { Derive the values from the sampling factors byte }
                    Vertical_Sampling_Factor := Sampling_Factors and $F;
                    Horizontal_Sampling_Factor := ( Sampling_Factors shr 4 ) and $F;
                    If Vertical_Sampling_Factor < Min_Vertical_Sample
                      then
                        Min_Vertical_Sample := Vertical_Sampling_Factor;
                    If Horizontal_Sampling_Factor < Min_Horizontal_Sample
                      then
                        Min_Horizontal_Sample := Horizontal_Sampling_Factor;
                  End;
             { For all the components, do... }
              For Indexer := 1 to Components do
                With Component_Array[ Indexer ], Layer_Info[ Indexer ] do
                  Begin
                   { Adjust the component }
                    Vertical_Sampling_Factor := Vertical_Sampling_Factor div Min_Vertical_Sample;
                    Horizontal_Sampling_Factor := Horizontal_Sampling_Factor div Min_Horizontal_Sample;
                   { Check and update the maximums }
                    If Vertical_Sampling_Factor > Max_Vertical_Sample
                      then
                        Max_Vertical_Sample := Vertical_Sampling_Factor;
                    If Horizontal_Sampling_Factor > Max_Horizontal_Sample
                      then
                        Max_Horizontal_Sample := Horizontal_Sampling_Factor;
                  End;
             { Set the return code }
              Get_Max_Sampling_Factor := 0;
            End;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Horizontal max sample is', Max_Horizontal_Sample );
        TWriteLnInt( Trace_File, Title + ': Vertical max sample is', Max_Vertical_Sample );
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read DQT block.

    This function reads and decodes a DQT block
    from the input file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_DQT_Block: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_DQT_Block';
      Var
        Value3: LongInt;
        My_Result,
        Block_Count: Integer_Type;
        Indexer: Word_Type;
        Value2,
        My_Block_Size: Word;
        Value1,
        Number_Of_QT,
        QT_Precision,
        QT_Information: Byte;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_DQT_Block := 0;
       { Read the block size }
        My_Result := In_File.Read_Word( My_Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( My_Block_Size ) error', My_Result );
             {$EndIf}
              Read_DQT_Block := My_Result;
              Exit;
            End;
       { Set the block count and check for error }
        Block_Count := My_Block_Size - 2;
       { Repeat, because there can be more than one table in this block }
        Repeat
         { Read in the QT information byte }
          My_Result := In_File.Read_Byte( QT_Information );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace1}
                TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( QT_Information ) error', My_Result );
               {$EndIf}
                Read_DQT_Block := My_Result;
                Exit;
              End;
          Dec( Block_Count );
         { Get the QT number }
          Number_Of_QT := QT_Information and $F;
         {$IfDef Trace1}
          TWriteLnInt( Trace_File, Title + ': Starting read for table', Number_Of_QT );
         {$EndIf}
          If Number_Of_QT > Max_Quantization_Tables
            then
              Begin
               {$IfDef Trace1}
                TWriteLnInt( Trace_File, Title + ' exiting, QT number out of range', Number_Of_QT );
               {$EndIf}
                Read_DQT_Block := Out_Of_Range;
                Exit;
              End;
         { Get the QT Precision }
          QT_Precision := ( QT_Information shr 4 ) and $F;
         {$IfDef Trace1}
          Case QT_Precision of
            0:
              TWriteLn( Trace_File, Title + ': Precision is 8 bits' );
            1:
              TWriteLn( Trace_File, Title + ': Precision is 16 bits' );
            2:
              TWriteLn( Trace_File, Title + ': Precision is 24 bits' );
            3:
              TWriteLn( Trace_File, Title + ': Precision is 32 bits' );
            else
              TWriteLn( Trace_File, Title + ': Precision is Unknown' );
          End; {Case}
         {$EndIf}
          Indexer := 0;
          While ( Indexer < 64 ) and ( Block_Count > 0 ) and ( My_Result = 0 ) do
            Begin
              Case QT_Precision of
                0: { Byte sized }
                  Begin
                   { Read the byte }
                    My_Result := In_File.Read_Byte( Value1 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Value1 ) error', My_Result );
                         {$EndIf}
                          Read_DQT_Block := My_Result;
                          Exit;
                        End;
                    Dec( Block_Count );
                   { Store the byte }
                    Quantization_Array[ Number_Of_QT, Indexer ] := Value1;
                  End;
                1: { Word sized }
                  Begin
                   { Read the word }
                    My_Result := In_File.Read_Word( Value2 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( Value2 ) error', My_Result );
                         {$EndIf}
                          Read_DQT_Block := My_Result;
                          Exit;
                        End;
                    Dec( Block_Count, 2 );
                   { Store the word }
                    Quantization_Array[ Number_Of_QT, Indexer ] := Value2;
                  End;
                3: { DWord sized }
                  Begin
                   { Read the dword }
                    My_Result := In_File.Read_LongInt( Value3 );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ' exiting, Read_LongInt( Value3 ) error', My_Result );
                         {$EndIf}
                          Read_DQT_Block := My_Result;
                          Exit;
                        End;
                    Dec( Block_Count, 4 );
                   { Store the word }
                    Quantization_Array[ Number_Of_QT, Indexer ] := Value3;
                  End;
                else
                  Begin
                   {$IfDef Trace1}
                    TWriteLnInt( Trace_File, Title + ' exiting, QT_Precision invalid', QT_Precision );
                   {$EndIf}
                    My_Result := Unsupported_Format;
                    Exit;
                  End;
              End; {case}
              Inc( Indexer );
            End;
         {$IfDef Trace3}
         { Write out the Quantization table }
          Write_Quantization_Table( Quantization_Array[ Number_Of_QT ] );
         {$EndIf}
       { Go around for the next table }
        Until ( Block_Count <= 0 ) or ( My_Result <> 0 );
       { Verify that our read was good }
        If ( My_Result = 0 ) and ( Block_Count <> 0 )
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Block_Count is', Block_Count );
             {$EndIf}
              My_Result := Invalid_Format;
            End;
       { Set the return code }
        Read_DQT_Block := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Skip rest of block.

    This function skips the rest of the data
    block.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Skip_Rest_Of_Block( Block_Count: Integer_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Skip_Rest_Of_Block';
      Var
        My_Result: Integer_Type;
        Extra: Byte;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting for ' + ToStr( Block_Count ) + ' bytes' );
       {$EndIf}
        My_Result := 0;
        While ( Block_Count > 0 ) and ( My_Result = 0 ) Do
          Begin
            My_Result := In_File.Read_Byte( Extra );
            Dec( Block_Count );
          End;
       { Set the return code }
        Skip_Rest_Of_Block := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read comment.

    This function skips past the rest of the data
    block.  It may be overridden by the descendent
    object to retrieve the comment if desired.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function JPEG_Decoder.Read_Comment: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_Comment';
      Var
        My_Result: Integer_Type;
        Block_Size: Word;
        Extra: Byte;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Get the block size }
        My_Result := In_File.Read_Word( Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( Block_Size ) error', My_Result );
             {$EndIf}
              Read_Comment := My_Result;
              Exit;
            End;
       { Adjust the size }
        Dec( Block_Size, 2 );
       { Skip the rest of the block }
        While ( Block_Size > 0 ) and ( My_Result = 0 ) do
          Begin
            My_Result := In_File.Read_Byte( Extra );
            Dec( Block_Size );
          End;
       { Set the return code }
        Read_Comment := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read APP0 block.

    This function reads the APP block for the
    JPEG decoder.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_APP0_Block: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_APP0_Block';
      Var
        My_Result,
        Block_Count: Integer_Type;
        My_Block_Size: Word;
        My_APP_Block: APP_Block;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_APP0_Block := 0;
       { Read the block size }
        My_Result := In_File.Read_Word( My_Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( My_Block_Size ) error', My_Result );
             {$EndIf}
              Read_APP0_Block := My_Result;
              Exit;
            End;
       { Set the block count and check for error }
        Block_Count := My_Block_Size - 2;
       { Verify that the block is big enough for the read }
        If Block_Count < SizeOf( My_APP_Block )
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Block_Size too small!', Block_Count );
             {$EndIf}
              Read_APP0_Block := Invalid_Structure;
              Exit;
            End;
       { Read the block }
        My_Result := In_File.Read_Block( My_APP_Block, SizeOf( My_APP_Block ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Block( My_APP_Block ) error', My_Result );
             {$EndIf}
              Read_APP0_Block := My_Result;
              Exit;
            End;
        Dec( Block_Count, SizeOf( My_APP_Block ) );
       { Now lets check out the APP Block! }
        With My_APP_Block do
          Begin
           { Check for JFIF image }
            If Identifier = 'JFIF' + #0
              then
                Encoding_Style := JFIF
              else
                If Identifier = 'JFXX' + #0
                  then
                    Begin
                     { This is a JFIF extention (An encoded thumbnail?), skip the rest }
                     { Next byte identifies what kind of thumbnail follows
                      $10 = JPEG thumbnail
                      $11 = 1 byte per pixel thumbnail ( indexed into palette? )
                      $13 = 3 bytes per pixel thumbnail ( TrueColor ) }
                      Read_APP0_Block := Skip_Rest_Of_Block( Block_Count );
                     {$IfDef Trace1}
                      TWriteLn( Trace_File, Title + ' exiting, JFiF extention!' );
                     {$EndIf}
                     { and exit }
                      Exit;
                    End
                  else
                    Begin
{Unfinished}
                    End;
           { Check the major revision }
            If Major_Revision <> 1
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ' exiting, Major Revision wrong:', Major_Revision );
                 {$EndIf}
                  Read_APP0_Block := Invalid_Format;
                  Exit;
                End;
           { Check for density unit }
            If Density_Unit <> 0
              then
                Begin
                 { Convert value if needed }
                  SwapWord( X_Density, NeedSwap );
                  SwapWord( Y_Density, NeedSwap );
                 { Make sure that the values are valid }
                  If ( X_Density = 0 ) or ( Y_Density = 0 )
                    then
                      Begin
                       {$IfDef Trace1}
                        TWriteLn( Trace_File, Title + ' exiting, Bad image dimensions!' );
                       {$EndIf}
                        Read_APP0_Block := Internal_Error;
                        Exit;
                      End;
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ': X_Density is', X_Density );
                  TWriteLnInt( Trace_File, Title + ': Y_Density is', Y_Density );
                 {$EndIf}
                End;
           { Check for thumbnail }
            If ( T_Width > 0 ) and ( T_Height > 0 )
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Thumbnail present, attempting read!' );
                 {$EndIf}
                 { Thumbnail should be present }
                  If Block_Count < ( T_Width * T_Height * 3 )
                    then
                      Begin
                       {$IfDef Trace1}
                        TWriteLnInt( Trace_File, Title + ' exiting, Invalid Thumbnail size!', My_Block_Size );
                       {$EndIf}
                        Read_APP0_Block := Invalid_Structure;
                        Exit;
                      End;
                 { Read the thumbnail }
                  My_Result := Read_JPEG_Thumbnail( T_Width, T_Height, Block_Count );
                End;
          End;
       { Skip any additional leftover data }
        Read_APP0_Block := Skip_Rest_Of_Block( Block_Count );
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  JPEG Decoder - Read SOS BaseLine (Block).

    This function decodes a baseline DCT SOS block for the
    JPEG decoder.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Function JPEG_Decoder.Read_SOS_BaseLine( Var Progress: Word ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_SOS_BaseLine';
      Type
        Components_Data_Array_Type = packed Array[ 1 .. 4 ] of Component_Data_Type;
        Component_Array_Type = packed Array[ 1 .. 4 ] of Byte;
      Var
        Use_Components: Components_Data_Array_Type;
        Use_Component: Component_Array_Type;

     (* This sub-function handles only one component, most likely a grayscale image *)
      Function Process_Sequential: Integer_Type;
        Const
          Title = 'JPEG_Decoder.Read_SOS_BaseLine.Process_Sequential';
        Var
          My_Result: Integer_Type;
          AC_Table,
          DC_Table: Word_Type;
        Begin
         {$IfDef Trace1}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          My_Result := 0;
          With Use_Components[ Use_Component[ 1 ] ], Layer_Info[ Use_Component[ 1 ] ] do
            Begin
              DC := 0;
              With Component_Array[ Use_Component[ 1 ] ] do
                Begin
                 { Figure out how many sampling block sizes in the appropriate axis }
                  Vertical_Block_Size := ( 8 * Max_Vertical_Sample ) div Vertical_Sampling_Factor;
                  Horizontal_Block_Size := ( 8 * Max_Horizontal_Sample ) div Horizontal_Sampling_Factor;
                 { Figure out the amount of blocks for each axis }
                  Vertical_Block_Amount := ( Image_Height + Pred( Vertical_Block_Size ) ) div Vertical_Block_Size;
                  Horizontal_Block_Amount := ( Image_Width + Pred( Horizontal_Block_Size ) ) div Horizontal_Block_Size;
                 { Adjust the estimated amount of blocks we need to decode }
                  Inc( Calculated_Block_Amount, ( Vertical_Block_Amount * Horizontal_Block_Amount ) );
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ': Image width is', Image_Width );
                  TWriteLnInt( Trace_File, Title + ': Image height is', Image_Height );
                  TWriteLnInt( Trace_file, Title + ': Horizontal sampling factor is', Horizontal_Sampling_Factor );
                  TWriteLnInt( Trace_File, Title + ': Horizontal block Amount is', Horizontal_Block_Amount );
                  TWriteLnInt( Trace_File, Title + ': Vertical sampling factor is', Vertical_Sampling_Factor );
                  TWriteLnInt( Trace_File, Title + ': Vertical block amount is', Vertical_Block_Amount );
                 {$EndIf}
                End;
              Case Use_Component[ Component_ID ] of
                Layer_Y:
                  Begin
                    AC_Table := Huffman_Tables and $F;
                    DC_Table := ( Huffman_Tables shr 4 ) and $F;
                    My_Result := Read_Scan( Y_Stream, Component_Array[ Use_Component[ 1 ] ], DC_Table, AC_Table,
                                            Horizontal_Block_Amount, Vertical_Block_Amount, Layer_Info[ 1 ].DC );
                  End;
                Layer_Cb:
                  Begin
                    AC_Table := Huffman_Tables and $F;
                    DC_Table := ( Huffman_Tables shr 4 ) and $F;
                    My_Result := Read_Scan( Cb_Stream, Component_Array[ Use_Component[ 1 ] ], DC_Table, AC_Table,
                                            Horizontal_Block_Amount, Vertical_Block_Amount, Layer_Info[ 1 ].DC );
                  End;
                Layer_Cr:
                  Begin
                    AC_Table := Huffman_Tables and $F;
                    DC_Table := ( Huffman_Tables shr 4 ) and $F;
                    My_Result := Read_Scan( Cr_Stream, Component_Array[ Use_Component[ 1 ] ], DC_Table, AC_Table,
                                            Horizontal_Block_Amount, Vertical_Block_Amount, Layer_Info[ 1 ].DC );
                  End;
                Layer_I:
                  Begin
                    AC_Table := Huffman_Tables and $F;
                    DC_Table := ( Huffman_Tables shr 4 ) and $F;
{Unfinished}
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ': Layer_I section is unfinished!' );
                   {$EndIf}
                    My_Result := Unfinished;
                  End;
                Layer_Q:
                  Begin
                    AC_Table := Huffman_Tables and $F;
                    DC_Table := ( Huffman_Tables shr 4 ) and $F;
{Unfinished}
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ': Layer_Q section is unfinished!' );
                   {$EndIf}
                    My_Result := Unfinished;
                  End;
              End; {case}
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace1}
                    TWriteLnInt( Trace_File, Title + ' exiting, Process layer error', My_Result );
                   {$EndIf}
                    Process_Sequential := My_Result;
                    Exit;
                  End;
             { Update progress indicator }
              Update_Progress( Progress, 10 );
            End;
         { Check for errors }
          If My_Result = 0
            then
              My_Result := In_File.Dump_Remaining_Bits;
          If My_Result = Found_End
            then
              My_Result := 0;
         { Set return code }
          Process_Sequential := My_Result;
         {$IfDef Trace1}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

     (* This Sub-function processes an interleaved file *)
      Function Process_Interleaved( Number_Of_Components: Word_Type ): Integer_Type;
        Const
          Title = 'JPEG_Decoder.Read_SOS_BaseLine.Process_Interleaved';
        Var
          Progress_Max,
          Expected_Layer_Blocks: LongInt;
          My_Result: Integer_Type;
          Indexer,
          AC_Table,
          DC_Table,
          My_Component: Word_Type;
        Begin
         {$IfDef Trace1}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
         { Initialize variables }
          My_Result := 0;
         { Let's calculate this information }
          For Indexer := 1 to Number_Of_Components do
            With Layer_Info[ Indexer ] do
              Begin
               { Figure out how many sampling block sizes in the appropriate axis }
                Vertical_Block_Size := ( 8 * Max_Vertical_Sample ) div Vertical_Sampling_Factor;
                Horizontal_Block_Size := ( 8 * Max_Horizontal_Sample ) div Horizontal_Sampling_Factor;
               { Figure out the amount of blocks for each axis }
                Vertical_Block_Amount := ( Image_Height + Pred( Vertical_Block_Size ) ) div Vertical_Block_Size;
                Horizontal_Block_Amount := ( Image_Width + Pred( Horizontal_Block_Size ) ) div Horizontal_Block_Size;
                Expected_Layer_Blocks := Vertical_Block_Amount * Horizontal_Block_Amount;
               {$IfDef Trace1}
                TWriteLnInt( Trace_File, Title + ': For layer', Indexer );
                TWriteLnInt( Trace_File, Title + ':   horizontal block size is', Horizontal_Block_Size );
                TWriteLnInt( Trace_File, Title + ':   horizontal block amount is', Horizontal_Block_Amount );
                TWriteLnInt( Trace_File, Title + ':   vertical block size is', Vertical_Block_Size );
                TWriteLnInt( Trace_File, Title + ':   vertical block amount is', Vertical_Block_Amount );
                TWriteLnInt( Trace_File, Title + ':   Expected blocks is', Expected_Layer_Blocks );
                Case Use_Component[ Indexer ] of
                  Layer_Y:
                    TWriteLn( Trace_File, Title + ':   This is the Y Layer' );
                  Layer_Cb:
                    TWriteLn( Trace_File, Title + ':   This is the Cb Layer' );
                  Layer_Cr:
                    TWriteLn( Trace_File, Title + ':   This is the Cr Layer' );
                  Layer_I:
                    TWriteLn( Trace_File, Title + ':   This is the I Layer' );
                  Layer_Q:
                    TWriteLn( Trace_File, Title + ':   This is the Q Layer' );
                  else
                    TWriteLnInt( Trace_File, Title + ':   This is an error', Use_Component[ Indexer ] );
                End; {case}
               {$EndIf}
               { Adjust the estimated amount of blocks we need to decode }
                Inc( Calculated_Block_Amount, Expected_Layer_Blocks );
                DC := 0;
               { Update progress indicator }
                Update_Progress( Progress, 1 );
              End;
         {$IfDef Trace1}
          TWriteLnInt( Trace_File, Title + ': Total blocks expected is', Calculated_Block_Amount );
         {$EndIf}
         { This is used for progress indicator }
          Progress_Max := Calculated_Block_Amount * 3;
         { Start our main loop }
          Repeat
           { For each component, we read in the sub-components }
            For Indexer := 1 to Number_Of_Components do
              Begin
               { Remap the component to use }
                My_Component := Use_Component[ Indexer ];
                With Use_Components[ My_Component ], Layer_Info[ My_Component ] do
                  Begin
                    Case My_Component of
                      Layer_Y:
                        Begin
                          AC_Table := Huffman_Tables and $F;
                          DC_Table := ( Huffman_Tables shr 4 ) and $F;
                          My_Result := Read_Scan( Y_Stream, Component_Array[ My_Component ], DC_Table,
                                                  AC_Table, Horizontal_Sampling_Factor,
                                                  Vertical_Sampling_Factor, Layer_Info[ My_Component ].DC );
                        End;
                      Layer_Cb:
                        Begin
                          AC_Table := Huffman_Tables and $F;
                          DC_Table := ( Huffman_Tables shr 4 ) and $F;
                          My_Result := Read_Scan( Cb_Stream, Component_Array[ My_Component ], DC_Table,
                                                  AC_Table, Horizontal_Sampling_Factor,
                                                  Vertical_Sampling_Factor, Layer_Info[ My_Component ].DC );
                        End;
                      Layer_Cr:
                        Begin
                          AC_Table := Huffman_Tables and $F;
                          DC_Table := ( Huffman_Tables shr 4 ) and $F;
                          My_Result := Read_Scan( Cr_Stream, Component_Array[ My_Component ], DC_Table,
                                                  AC_Table, Horizontal_Sampling_Factor,
                                                  Vertical_Sampling_Factor, Layer_Info[ My_Component ].DC );
                        End;
                      Layer_I:
                        Begin
                          AC_Table := Huffman_Tables and $F;
                          DC_Table := ( Huffman_Tables shr 4 ) and $F;
{Unfinished}
                         {$IfDef Trace1}
                          TWriteLn( Trace_File, Title + ': Layer_I section is unfinished!' );
                         {$EndIf}
                          My_Result := Unfinished;
                        End;
                      Layer_Q:
                        Begin
                          AC_Table := Huffman_Tables and $F;
                          DC_Table := ( Huffman_Tables shr 4 ) and $F;
{Unfinished}
                         {$IfDef Trace1}
                          TWriteLn( Trace_File, Title + ': Layer_Q section is unfinished!' );
                         {$EndIf}
                          My_Result := Unfinished;
                        End;
                    End; {case}
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ' exiting, Process layer error', My_Result );
                         {$EndIf}
                          Process_Interleaved := My_Result;
                          Exit;
                        End;
                  End;
                End;
           { Here we update the progress }
            Progress := Calculate_Progress( Blocks_Processed, Progress_Max );
          Until ( My_Result <> 0 ) or ( Blocks_Processed >= Calculated_Block_Amount );
         { Done with the loop, check for EOS marker }
          If My_Result = Found_End
            then
              My_Result := 0;
         { Set up the return code }
          Process_Interleaved := My_Result;
         {$IfDef Trace1}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Var
       {$IfDef Debug}
        Start_Time: LongInt;
       {$EndIf}
        Indexer,
        My_Result,
        Block_Count: Integer_Type;
        My_Component,
        Components_Size: Word_Type;
        Extra_Data: SOS_Trailing_Block;
        My_Block_Size: Word;
        Look,
        Number_Of_Components: Byte;
        Interleaved: Boolean;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Read_SOS_BaseLine := 0;
       {$IfDef Debug}
       { Get the starting time }
        Start_Time := Start_Timer;
       {$EndIf}
       { Read the block size }
        My_Result := In_File.Read_Word( My_Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( My_Block_Size ) error', My_Result );
             {$EndIf}
              Read_SOS_BaseLine := My_Result;
              Exit;
            End;
       { Adjust the block size }
        Dec( My_Block_Size, 2 );
       { Set the block count and check for error }
        Block_Count := My_Block_Size;
        If Block_Count < 1
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Out of Data!' );
             {$EndIf}
              Read_SOS_BaseLine := Invalid_Format;
              Exit;
            End;
       { Read in the number of components }
        My_Result := In_File.Read_Byte( Number_Of_Components );
        Dec( Block_Count );
        If Block_Count < 1
          then
            My_Result := Invalid_Format;
       { Exit if we have an error }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Number_Of_Components ) error', My_Result );
             {$EndIf}
              Read_SOS_BaseLine := My_Result;
              Exit;
            End;
       { Check to make sure it's valid }
        If not ( Number_Of_Components in [ 1 .. 4 ] )
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Number_Of_Components out of range!' );
             {$EndIf}
              Read_SOS_BaseLine := Out_Of_Range;
              Exit;
            End;
       { Calculate the component block size and test it }
        Components_Size := Number_Of_Components; { Force Turbo Pascal to use word size calculations }
        Components_Size := Components_Size * SizeOf( Component_Data_Type );
        If ( Block_Count < Components_Size ) or ( Components_Size > SizeOf( Use_Components ) )
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Out of Data(2)!' );
             {$EndIf}
              Read_SOS_BaseLine := Invalid_Format;
              Exit;
            End;
       { Initialize the component block, just in case }
        FillChar( Use_Components, SizeOf( Use_Components ), #0 );
       { Read in the component block }
        My_Result := In_File.Read_Block( Use_Components, Components_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Use_Components read error', My_Result );
             {$EndIf}
              Read_SOS_BaseLine := My_Result;
              Exit;
            End;
        Dec( Block_Count, Components_Size );
       { We have 3 extra data bytes to read }
        If Block_Count < 3
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Out of Data(3)!', Block_Count );
             {$EndIf}
              Read_SOS_BaseLine := Invalid_Format;
              Exit;
            End;
        My_Result := In_File.Read_Block( Extra_Data, 3 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Extra_Data read error', My_Result );
             {$EndIf}
              Read_SOS_BaseLine := My_Result;
              Exit;
            End;
        Dec( Block_Count, 3 );
        If ( Extra_Data.SS <> 0 ) or ( Extra_Data.SE <> 63 ) or ( Extra_Data.A <> 0 )
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Not a Sequential DCT image' );
              TWriteLnInt( Trace_File, Title + ' SS is ', Extra_Data.SS );
              TWriteLnInt( Trace_File, Title + ' SE is ', Extra_Data.SE );
              TWriteLnInt( Trace_File, Title + '  A is ', Extra_Data.A );
             {$EndIf}
              Read_SOS_BaseLine := Unsupported_Format;
              Exit;
            End;
        If Block_Count <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Leftover block elements!' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Leftover block elements!', Invalid_Format );
             {$EndIf}
            End;
       { Enable the Skip mechanism }
        In_File.Skip_FF00 := True;
       { Here is where we do the majoritiy of the decoding }
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Number of components is', Number_Of_Components );
       {$EndIf}
       { Determine if interleaved as per the specifications }
        Interleaved := Number_Of_Components <> 1;
       { Go through the list and verify everything }
        For Indexer := 1 to Number_Of_Components do
          With Use_Components[ Indexer ] do
            Begin
             { Normally these match up by the one to one }
              If ( Component_ID in [ 1 .. Max_Components ] ) and
                 ( Component_ID = Component_Array[ Component_ID ].ID )
                then
                  Use_Component[ Indexer ] := Component_ID
                else
                  Begin
                   { If this is the case, they're not matched up }
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ': Attempting ID matchup!' );
                   {$EndIf}
                   { Just in case they're not matched up }
                    Use_Component[ Indexer ] := $FF;
                    For Look := 1 to Components do
                      Begin
                       {$IfDef Trace1}
                        TWriteLnInt( Trace_File, Title + ': Checking ID: ', Component_Array[ Look ].ID );
                       {$EndIF}
                        If Component_Array[ Look ].ID = Component_ID
                          then
                            Use_Component[ Indexer ] := Look;
                      End;
                   { Verify we came out of the loop with something that matches }
                    If Use_Component[ Indexer ] in [ 1 .. Max_Components ]
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ': Matchup value is', Use_Component[ Indexer ] );
                         {$EndIf}
                        End
                      else
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ' exiting, Component_ID matchup failed', Component_ID );
                         {$EndIf}
                          Read_SOS_BaseLine := Out_Of_Range;
                          Exit;
                        End;
                  End;
            End;
       { Now we set up the streams, one for each layer }
        For Indexer := 1 to Number_Of_Components do
          Begin
            My_Component := Use_Component[ Indexer ];
            With Use_Components[ My_Component ] do
              Begin
                Case My_Component of
                  Layer_Y:
                    Begin
                     { Set up the Y layer file }
                      Sample_Elements := Sample_Elements + [ Y ];
                      Y_Stream.Start_Up( Y_File, My_Result );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace1}
                            TWriteLnInt( Trace_File, Title + ' exiting, Start_Up( Y_File ) error', My_Result );
                           {$EndIf}
                            Read_SOS_BaseLine := My_Result;
                            Exit;
                          End;
                    End;
                  Layer_Cb:
                    Begin
                     { Set up the Cb layer file }
                      Sample_Elements := Sample_Elements + [ Cb ];
                      Cb_Stream.Start_Up( Cb_File, My_Result );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace1}
                            TWriteLnInt( Trace_File, Title + ' exiting, Start_Up( Cb_File ) error', My_Result );
                           {$EndIf}
                            Read_SOS_BaseLine := My_Result;
                            Exit;
                          End;
                    End;
                  Layer_Cr:
                    Begin
                     { Set up the Cr layer file }
                      Sample_Elements := Sample_Elements + [ Cr ];
                      Cr_Stream.Start_Up( Cr_File, My_Result );
                      If My_Result <> 0
                        then
                          Begin
                           {$IfDef Trace1}
                            TWriteLnInt( Trace_File, Title + ' exiting, Start_Up( Cr_File ) error', My_Result );
                           {$EndIf}
                            Read_SOS_BaseLine := My_Result;
                            Exit;
                          End;
                    End;
                  Layer_I:
                    Begin
                     { Set up the I layer file }
                      Sample_Elements := Sample_Elements + [ I ];
{Unfinished}
                      Read_SOS_BaseLine := Unfinished;
                     {$IfDef Trace1}
                      TWriteLn( Trace_File, Title + ' exiting, Unfinished Layer_I' );
                     {$EndIf}
                      Exit;
                    End;
                  Layer_Q:
                    Begin
                     { Set up the Q layer file }
                      Sample_Elements := Sample_Elements + [ Q ];
{Unfinished}
                      Read_SOS_BaseLine := Unfinished;
                     {$IfDef Trace1}
                      TWriteLn( Trace_File, Title + ' exiting, Unfinished Layer_Q' );
                     {$EndIf}
                      Exit;
                    End;
                  else
                    Begin
                     {$IfDef Trace1}
                      TWriteLnInt( Trace_File, Title + ': Invalid Layer', Component_ID );
                     {$EndIf}
                     {$IfDef ErrorDialog}
                      Error_Dialog( 'PicJPGCr.' + Title + ': Invalid layer error', Out_Of_Range );
                     {$EndIf}
                      Read_SOS_BaseLine := Out_Of_Range;
                      Exit;
                    End;
                End; {case}
              End;
          End;
       { Now we run through the file, seperating each layer to it's appropriate color element file }
        If Interleaved
          then
            My_Result := Process_Interleaved( Number_Of_Components )
          else
            My_Result := Process_Sequential;
       { If these two values are the same... }
        If Blocks_Processed = Calculated_Block_Amount
          then
            Begin
              { we got all the blocks processed }
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': Finished all the blocks!' );
             {$EndIf}
            End
          else
            Begin
             { We only managed a portion of our goal }
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': finished ' + ToStr( Blocks_Processed ) +
                        ' of ' + ToStr( Calculated_Block_Amount ) + ' blocks!' );
             {$EndIf}
            End;
       { Make sure the sample initialization is done.  We're now going to use this thread for another task }
        My_Result := Finish_Unified_Initialize;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ', exiting: Finish_Unified_Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Finish_Unified_Initialize error', My_Result );
             {$EndIf}
              Read_SOS_BaseLine := My_Result;
              Exit;
            End;
       {$IfDef Debug}
       { Calculate the time for the first phase and get ready for the second }
        Phase1 := End_Timer( Start_Time );
        Start_Time := Start_Timer;
       {$EndIf}
       { Now we go though and start the channel decoding for the second phase }
        For Indexer := 1 to Number_Of_Components do
          Begin
            My_Component := Use_Component[ Indexer ];
            With Use_Components[ My_Component ] do
              Case My_Component of
                Layer_Y:
                  Begin
                   { Do the Y channel decoding }
                    My_Result := Start_Y_Decode( My_Component );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ': Start_Y_Decode error', My_Result );
                         {$EndIf}
                        End;
                  End;
                Layer_Cb:
                  Begin
                   { Do the Cb channel decoding }
                    My_Result := Start_Cb_Decode( My_Component );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ': Start_Cb_Decode error', My_Result );
                         {$EndIf}
                        End;
                  End;
                Layer_Cr:
                  Begin
                   { Do the Cr channel decoding }
                    My_Result := Start_Cr_Decode( My_Component );
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ': Start_Cr_Decode error', My_Result );
                         {$EndIf}
                        End;
                  End;
                Layer_I:
                  Begin
{Unfinished}
                    Read_SOS_BaseLine := Unfinished;
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ' exiting, Unfinished Layer_I' );
                   {$EndIf}
                    Exit;
                  End;
                Layer_Q:
                  Begin
{Unfinished}
                    Read_SOS_BaseLine := Unfinished;
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ' exiting, Unfinished Layer_Q' );
                   {$EndIf}
                    Exit;
                  End;
              End; {Case}
          End;
       { Update the progress }
        If Progress < $4FFF
          then
            Progress := $4FFF;
       { Now we wait until each thread has finished it's decoding }
        For Indexer := Number_Of_Components downto 1 do
          Begin
            My_Component := Use_Component[ Indexer ];
            With Use_Components[ My_Component ] do
              Case My_Component of
                Layer_Y:
                  Begin
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ': Checking Y_Stream to see if it''s finished!' );
                   {$EndIf}
                    My_Result := Finish_Y_Decode;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ': Finish_Y_Decode error', My_Result );
                         {$EndIf}
                          Read_SOS_BaseLine := My_Result;
                        End;
                   { May as well close this stream since we're finished with it }
                    Y_Stream.Finish_Up;
                  End;
                Layer_Cb:
                  Begin
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ': Checking Cb_Stream to see if it''s finished!' );
                   {$EndIf}
                    My_Result := Finish_Cb_Decode;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ': Finish_Cb_Decode error', My_Result );
                         {$EndIf}
                          Read_SOS_BaseLine := My_Result;
                        End;
                   { May as well close this stream since we're finished with it }
                    Cb_Stream.Finish_Up;
                  End;
                Layer_Cr:
                  Begin
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ': Checking Cr_Stream to see if it''s finished!' );
                   {$EndIf}
                    My_Result := Finish_Cr_Decode;
                    If My_Result <> 0
                      then
                        Begin
                         {$IfDef Trace1}
                          TWriteLnInt( Trace_File, Title + ': Finish_Cr_Decode error', My_Result );
                         {$EndIf}
                          Read_SOS_BaseLine := My_Result;
                        End;
                   { May as well close this stream since we're finished with it }
                    Cr_Stream.Finish_Up;
                  End;
                Layer_I:
                  Begin
{Unfinished}
                    Read_SOS_BaseLine := Unfinished;
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ' exiting, Unfinished Layer_I' );
                   {$EndIf}
                    Exit;
                  End;
                Layer_Q:
                  Begin
{Unfinished}
                    Read_SOS_BaseLine := Unfinished;
                   {$IfDef Trace1}
                    TWriteLn( Trace_File, Title + ' exiting, Unfinished Layer_Q' );
                   {$EndIf}
                    Exit;
                  End;
              End; {case}
          End;
       { By the time we get here, the sample stream should be filled }
       { Update the progress }
        If Progress < $8FFF
          then
            Progress := $8FFF;
       {$IfDef Debug}
       { Calculate the time for the second phase and get ready for the third }
        Phase2 := End_Timer( Start_Time );
        Start_Time := Start_Timer;
       {$EndIf}
       { Final phase: We convert all the samples into the final image colorspace }
        If ( Sample_Elements = [ Y, Cr, Cb ] ) or ( Sample_Elements = [ Y ] )
          then
            My_Result := Write_Samples_YCbCr( Progress )
          else
            My_Result := Unfinished;
       { Set the return code }
        If My_Result <> 0
          then
            Read_SOS_BaseLine := My_Result;
       {$IfDef Debug}
       { Calculate the time for the third phase }
        Phase3 := End_Timer( Start_Time );
       {$EndIf}
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  JPEG Decoder - Read SOS Progressive (Block).

    This function decodes a Progressive DCT SOS block for the
    JPEG decoder.  It returns zero if successful, otherwise
    an error code.

***********************************************************)

    Function JPEG_Decoder.Read_SOS_Progressive( Var Progress: Word ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_SOS_Progressive';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{Unfinished}
        My_Result := Unfinished;
       { Set the return code }
        Read_SOS_Progressive := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIF}
      End;

(***************************************

  Function:  JPEG decoder - Read scan.

    This function reads and decodes a
    block of 64 byte vectors from the
    input stream and writes them to the
    output stream.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function JPEG_Decoder.Read_Scan( Var OutFile: Output_Stream_Type; Var Info: Component_Structure;
                                     DC_Table, AC_Table: Byte; Columns, Rows: Word; Var DC: LongInt ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_Scan';
      Var
        My_Vector: Vector_Structure;
        Current_Block,
        Expected_Blocks: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize value }
        My_Result := 0;
       { Calculate how many blocks we expect to process }
        Expected_Blocks := Rows; { Forces TurboPascal to do next calulation with 32-bit precision }
        Expected_Blocks := Expected_Blocks * Columns;
       { Initialize indexer }
        Current_Block := 1;
       { Read in all the expected vectors }
        While ( Current_Block <= Expected_Blocks ) and ( My_Result = 0 ) do
          Begin
           { Read in the vector }
            My_Result := Read_Vector64( My_Vector, Info, DC_Table, AC_Table or $10, DC );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ' exiting, Read_Vector64 error', My_Result );
                  TWriteLn( Trace_File, Title + ': Only managed to read ' + ToStr( Pred( Current_Block ) ) +
                            ' of ' + ToStr( Expected_Blocks ) + ' Blocks!' );
                 {$EndIf}
                  Read_Scan := My_Result;
                 { Let's fill up the remaining blocks with empty values }
                  While ( Current_Block <= Expected_Blocks ) do
                    Begin
                      My_Vector.Number := Current_Block;
                      My_Vector.Identity := Vector_Identifier - Current_Block;
                      My_Result := OutFile.Write_Block( My_Vector, SizeOf( My_Vector ) );
                      Inc( Current_Block );
                    End;
                  Exit;
                End;
           {$IfDef Trace3}
           { For debugging purposes, let's write out the vector to the trace file }
            Write_Vector( My_Vector.Vector );
           {$EndIf}
           { Write out the vector to the processing file }
            My_Result := OutFile.Write_Block( My_Vector, SizeOf( My_Vector ) );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ' Write_Block error', My_Result );
                  TWriteLn( Trace_File, Title + ': Only managed to write ' + ToStr( Pred( Current_Block ) ) +
                            ' of ' + ToStr( Expected_Blocks ) + ' Blocks!' );
                 {$EndIF}
                End;
           { Increment for the next block }
            Inc( Current_Block );
            If Abandon
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ' exiting, lack of memory' );
                 {$EndIf}
                  Read_Scan := Out_Of_Memory;
                  Exit;
                End;
          End;
       { Set return code }
        Read_Scan := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIF}
      End;

(***********************************************************

  Function:  JPEG decoder - Read DC classifiication.

    This function reads in the additional bits that are
    defined by the class value.  It returns zero if
    successful, otherwise an error code.

***********************************************************)

    Function JPEG_Decoder.Read_DC_Classification( My_Class: LongInt; Var DC_Value: LongInt ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_DC_Classification';
      Var
        VT,
        Additional_Bits: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Check the class }
        Case My_Class of
          0:
            Begin
              My_Result := 0;
              DC_Value := 0;
            End;
          1 .. 11:
            Begin
             { Read the bits }
              My_Result := In_File.Read_Bits( Additional_Bits, My_Class );
             { Perform calculations }
              Vt := 1 shl Pred( My_Class );
              If Additional_Bits < Vt
                then
                  DC_Value := Additional_Bits + Succ( -1 shl My_Class )
                else
                  DC_Value := Additional_Bits;
            End;
          else
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ': My_Class is out of range!' );
             {$EndIf}
              My_Result := Out_Of_Range;
            End;
        End; {case}
       { Set the return code }
        Read_DC_Classification := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Returned DC_Value is ', DC_Value );
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***************************************

  Function:  JPEG decoder - Extend.

    This function extends the code.

***************************************)

    Function JPEG_Decoder.Extend( Additional, Magnitude: LongInt ): LongInt;
      Const
        Title = 'JPEG_Decoder.Extend';
      Var
        Vt: LongInt;
      Begin
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Vt := 1 shl Pred( Magnitude );
        If Additional < Vt
          then
            Extend := Additional + Succ( -1 shl Magnitude )
          else
            Extend := Additional;
       {$IfDef Trace2}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Read vector 64.

    This function decodes and reads in the 64
    element vector from the input stream.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function JPEG_Decoder.Read_Vector64( Var My_Vector: Vector_Structure; Var Info: Component_Structure;
                                         DC_Table, AC_Table: Byte; Var DC: LongInt ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_Vector64';
      Var
        My_Code,
        My_Value,
        DC_Value,
        Additional_Bits: LongInt;
        My_Result: Integer_Type;
        Indexer: Word_Type;
        Category,
        Number_Of_Zeros: Byte;
      Begin
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' starting for vector', Succ( Blocks_Processed ) );
       {$EndIf}
       { Initialize the vector to zero }
        For Indexer := 0 to 63 do
          My_Vector.Vector[ Indexer ] := 0;
       { Fetch a valid Huffman code from DC Table }
        My_Result := Read_Huffman_Code( DC_Table, My_Code, My_Value );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Huffman_Code( DC ) error', My_Result );
             {$EndIf}
              Read_Vector64 := My_Result;
              Exit;
            End;
       { See at what category this huffman code corresponds }
        My_Result := Read_DC_Classification( My_Value, DC_Value );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_DC_Classification error', My_Result );
             {$EndIf}
              Read_Vector64 := My_Result;
              Exit;
            End;
       { Add Diff to DC }
        Inc( DC, DC_Value );
       { First value in the 64 vector is DC }
        My_Vector.Vector[ 0 ] := DC;
       { Now get the remaining coefficients for the vector... }
        Indexer := 1;
        While Indexer < 64 do
          Begin
           { Fetch a valid Huffman code from AC table }
            My_Result := Read_Huffman_Code( AC_Table, My_Code, My_Value );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ' exiting, Read_Huffman_Code( AC ) error', My_Result );
                 {$EndIf}
                  Read_Vector64 := My_Result;
                  Exit;
                End;
           { If the code is ( 0, 0 ) then we're done with this vector }
            If My_Value = 0
              then
                Indexer := 64
              else
                Begin
                 { Decode the huffman code: The Huffman code corresponds to ( nr_of_Previous_0, Category ) }
                  Number_Of_Zeros := ( My_Value shr 4 ) and $F;
                  Category := My_Value and $F;
                 { Process the code }
                  If Category <> 0
                    then
                      Begin
                       { Fetch N = Category bits, and determine what value is represented by
                         ( Category, the N bits fetched )=AC_Coefficient }
                        My_Result := In_File.Read_Bits( Additional_Bits, Category );
                        If My_Result <> 0
                          then
                            Begin
                             {$IfDef Trace1}
                              TWriteLnInt( Trace_File, Title + ' exiting, Read_Bits error', My_Result );
                             {$EndIf}
                              Read_Vector64 := My_Result;
                              Exit;
                            End;
                       { Write in the 64 vector, a number of zeros = nr_Of_Previous_Zero }
                       { Increment the AC_Counter with NR_Of_previous_0 }
                        Inc( Indexer, Number_Of_Zeros );
                       { Write AC_Coefficient in the vector: 'Vector[ AC_Counter ] = AC_Coefficient }
                        If Indexer < 64
                          then
                            My_Vector.Vector[ Indexer ] := Extend( Additional_Bits, Category );
                       { Get ready for next value }
                        Inc( Indexer );
                      end
                    else { Check for special case }
                      Case Number_Of_Zeros of
                        0:
                          Indexer := 64;
                        $F:
                          Inc( Indexer, 16 );
                        else
                          Begin
                           {$IfDef Trace1}
                            TWriteLn( Trace_File, Title + ' exiting, Catagory=0, Invalid zero numbers!' );
                           {$EndIf}
                           {$IfDef ErrorDialog}
                            Error_Dialog( 'PicJpgCr.' + Title + ': Catagory:Zero_Number invalid!', Out_Of_Range );
                           {$EndIf}
                            Read_Vector64 := Out_Of_Range;
                            Exit;
                          End;
                      End; {case}
                End;
          End;
       { Increment the processed counter }
        Inc( Blocks_Processed );
       { These extras help verify the integrity of the structures }
        My_Vector.Number := Blocks_Processed;
        My_Vector.Identity := Vector_Identifier - Blocks_Processed;
       { Set return code }
        Read_Vector64 := 0;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Initialize samples.

    This function sets up the stream for
    initializing the final combined samples then
    fills the sample stream with blank samples.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function JPEG_Decoder.Initialize_Samples( Number_Of_Samples: LongInt ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Initialize_Samples';
      Var
       {$IfDef UseMemory}
        My_Samples: Sample_Array_Pointer;
       {$EndIf}
        Indexer: LongInt;
       {$IfDef Debug}
        My_X,
        My_Y: Word;
       {$EndIf}
        My_Result: Integer_Type;
        Sample: Sample_Block_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Debug}
       { Initialize the Coordinates }
        My_X := 0;
        My_Y := 0;
       {$EndIf}
       { Initialize the write sample }
        Sample.Y := 0;
        Sample.Cb := 0;
        Sample.Cr := 0;
       {$IfDef UseMemory}
        My_Samples := Nil;
        Samples_Size := Succ( Number_Of_Samples ) * SizeOf( Sample_Block_Type );
        If Samples_Size <= BlockAvail
          then
            GetMem_Lock( My_Samples, Samples_Size );
        If My_Samples = Nil
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Memory allocation error', Out_Of_Memory );
             {$EndIf}
              Initialize_Samples := Out_Of_Memory;
              Samples_Size := 0;
              Abandon := True;
              Exit;
            End;
       {$Else}
       { Goto the start of the file }
        My_Result := Sample_Stream.Goto_Position( 0 );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Goto_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Goto_Position error', My_Result );
             {$EndIf}
              Initialize_Samples := My_Result;
              Exit;
            End;
       {$EndIf} {UseMemory}
       { Start the loop }
        For Indexer := 1 to Number_Of_Samples do
          Begin
           {$IfDef Debug}
            Sample.X_Value := My_X;
            Sample.Y_Value := My_Y;
            Inc( My_X );
            If My_X >= Sample_Width
              then
                Begin
                  My_X := 0;
                  Inc( My_Y );
                End;
            Sample.Number := Indexer;
           {$EndIf} {Debug}
           {$IfDef UseMemory}
            My_Samples^[ Indexer ] := Sample;
           {$Else}
            My_Result := Sample_Stream.Write_Block( Sample, SizeOf( Sample ) );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ' exiting, Write_Block error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'PicJpgCr.' + Title + ': Write_Block error', My_Result );
                 {$EndIf}
                  Initialize_Samples := My_Result;
                  Exit;
                End;
           {$EndIf} {UseMemory}
          End;
       {$IfDef UseMemory}
        Samples := My_Samples;
       {$EndIf} {UseMemory}
       { Set the return code }
        Initialize_Samples := 0;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  JPEG decoder - Start unified initialize.

    This function either starts a thread that will
    initializes the sample file that is going to be used to
    store the samples that are decoded, or it does the
    initialization itself.  It returns zero if successful,
    otherwise an error code.

***********************************************************)

    Function JPEG_Decoder.Start_Unified_Initialize( Number_Of_Samples: LongInt ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Start_Unified_Initialize';
      Var
        My_Result: Integer_Type;
       {$IfDef Threads}
        Thread_Pass_Data: Thread_Pass_Data_Type;
       {$EndIf}
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Threads}
       { Initialize variables }
        Thread_Pass_Data := Nil;
       { Allocate memory for passing data to the thread }
        Memory_Lock;
        New( Thread_Pass_Data );
        Memory_Unlock;
       { Check for failure }
        If Thread_Pass_Data = Nil
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Out of memory' );
             {$EndIf}
              Start_Unified_Initialize := Out_Of_Memory;
              Exit;
            End;
       { Set up all the parameters we're passing to the thread }
        Thread_Pass_Data^.Info := @Self;
        Thread_Pass_Data^.Samples := Number_Of_Samples;
       { Start the thread }
        My_Result := Thread_Assign_Task( S_Thread,
                                        {$IfDef VirtualPascal}
                                         Unified_Thread_Task,
                                        {$Else}
                                         @Unified_Thread_Task,
                                        {$EndIf} {VP}
                                         Thread_Pass_Data, True );
       {$Else}
       { Initialize samples without thread help }
        My_Result := Initialize_Samples( Number_Of_Samples );
       {$EndIf} {Threads}
       { Set the return code }
        Start_Unified_Initialize := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Start Y Decode.

    This function either starts a thread that will
    decode the Y channel or decodes the Y channel
    itself.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Start_Y_Decode( Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Start_Y_Decode';
      Var
        My_Result: Integer_Type;
       {$IfDef Threads}
        Thread_Pass_Data: Thread_Pass_Data_Type;
       {$EndIf}
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       {$IfDef Threads}
        Thread_Pass_Data := Nil;
       { Allocate memory for passing data between threads }
        Memory_Lock;
        New( Thread_Pass_Data );
        Memory_Unlock;
       { Check for allocation failure }
        If Thread_Pass_Data = Nil
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Out of memory' );
             {$EndIf}
              If Write_Y
                then
                  My_Result := Decode_Y_Samples( Component_Index );
             { Set the return value & return }
              Start_Y_Decode := My_Result;
              Exit;
            End;
       { Set up all the parameters we're passing to the thread }
        Thread_Pass_Data^.Info := @Self;
        Thread_Pass_Data^.Component_Index := Component_Index;
       { Start the thread }
        My_Result := Thread_Assign_Task( Y_Thread,
                                        {$IfDef VirtualPascal}
                                         Y_Thread_Task,
                                        {$Else}
                                         @Y_Thread_Task,
                                        {$EndIf} {VP}
                                         Thread_Pass_Data, True );
       {$Else}
        If Write_Y
          then
            Begin
             { Decode the y samples }
              My_Result := Decode_Y_Samples( Component_Index );
            End;
       {$EndIf} {Threads}
       { Set the return code }
        Start_Y_Decode := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Start Cb Decode.

    This function either starts a thread that will
    decode the Cb channel or decodes the Cb
    channel itself.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Start_Cb_Decode( Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Start_Cb_Decode';
      Var
        My_Result: Integer_Type;
       {$IfDef Threads}
        Thread_Pass_Data: Thread_Pass_Data_Type;
       {$EndIf}
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       {$IfDef Threads}
        Thread_Pass_Data := Nil;
       { Allocate memory for passing data }
        Memory_Lock;
        New( Thread_Pass_Data );
        Memory_Unlock;
       { Check for failure }
        If Thread_Pass_Data = Nil
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Out of memory' );
             {$EndIf}
              If Write_Cb
                then
                  My_Result := Decode_Cb_Samples( Component_Index );
             { Set the return code & return }
              Start_Cb_Decode := My_Result;
              Exit;
            End;
       { Set up all the parameters we're passing to the thread }
        Thread_Pass_Data^.Info := @Self;
        Thread_Pass_Data^.Component_Index := Component_Index;
       { Start the thread }
        My_Result := Thread_Assign_Task( Cb_Thread,
                                        {$IfDef VirtualPascal}
                                         Cb_Thread_Task,
                                        {$Else}
                                         @Cb_Thread_Task,
                                        {$EndIf} {VP}
                                         Thread_Pass_Data, True );
       {$Else}
        If Write_Cb
          then
            Begin
             { Decode the Cb samples }
              My_Result := Decode_Cb_Samples( Component_Index );
            End;
       {$EndIf} {Threads}
       { Set the return code }
        Start_Cb_Decode := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Start Cr Decode.

    This function either starts a thread that will
    decode the Cr channel or decodes the Cr
    channel itself.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Start_Cr_Decode( Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Start_Cr_Decode';
      Var
        My_Result: Integer_Type;
       {$IfDef Threads}
        Thread_Pass_Data: Thread_Pass_Data_Type;
       {$EndIf}
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize variables }
        My_Result := 0;
       {$IfDef Threads}
        Thread_Pass_Data := Nil;
       { Allocate memory for passing data }
        Memory_Lock;
        New( Thread_Pass_Data );
        Memory_Unlock;
       { Check for failure }
        If Thread_Pass_Data = Nil
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Out of memory' );
             {$EndIf}
              If Write_Cr
                then
                  My_Result := Decode_Cr_Samples( Component_Index );
             { Set the return code & return }
              Start_Cr_Decode := My_Result;
              Exit;
            End;
       { Set up all the parameters we're passing to the thread }
        Thread_Pass_Data^.Info := @Self;
        Thread_Pass_Data^.Component_Index := Component_Index;
       { Start the thread }
        My_Result := Thread_Assign_Task( Cr_Thread,
                                        {$IfDef VirtualPascal}
                                         Cr_Thread_Task,
                                        {$Else}
                                         @Cr_Thread_Task,
                                        {$EndIf} {VP}
                                         Thread_Pass_Data, True );
       {$Else}
        If Write_Cr
          then
            Begin
             { Decode the Cb samples }
              My_Result := Decode_Cr_Samples( Component_Index );
            End;
       {$EndIf} {Threads}
       { Set the return code }
        Start_Cr_Decode := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  JPEG decoder - Finish unified initialize.

    If using threads, this funtion will wait until the
    sample initializing thread has finished, then return
    it's return value back to the caller, otherwise it does
    nothing.  In either case the samples will be initialized
    when it returns, or there was a problem.

***********************************************************)

    Function JPEG_Decoder.Finish_Unified_Initialize: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Finish_Unified_Initialize';
      Var
        Thread_Return_Value: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Threads}
        My_Result := Wait_Task_Finished( S_Thread, Thread_Return_Value );
        If My_Result = 0
          then
            My_Result := Thread_Return_Value;
       {$Else}
        My_Result := 0;
       {$EndIf}
       { Set the return code }
        Finish_Unified_Initialize := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Finish Y decode.

    If using threads, this funtion will wait until
    the Y decoding thread has finished, then
    return it's return value back to the caller,
    otherwise it does nothing.  In either case the
    Y channel will be decoded when it returns, or
    there was a problem.

*************************************************)

    Function JPEG_Decoder.Finish_Y_Decode: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Finish_Y_Decode';
      Var
        Thread_Return_Value: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Threads}
        My_Result := Wait_Task_Finished( Y_Thread, Thread_Return_Value );
        If My_Result = 0
          then
            My_Result := Thread_Return_Value;
       {$Else}
        My_Result := 0;
       {$EndIf}
       { Set the return code }
        Finish_Y_Decode := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Finish Cb decode.

    If using threads, this funtion will wait until
    the Cb decoding thread has finished, then
    return it's return value back to the caller,
    otherwise it does nothing.  In either case the
    Cb channel will be decoded when it returns, or
    there was a problem.

*************************************************)

    Function JPEG_Decoder.Finish_Cb_Decode: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Finish_Cb_Decode';
      Var
        Thread_Return_Value: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Threads}
        My_Result := Wait_Task_Finished( Cb_Thread, Thread_Return_Value );
        If My_Result = 0
          then
            My_Result := Thread_Return_Value;
       {$Else}
        My_Result := 0;
       {$EndIf}
       { Set the return code }
        Finish_Cb_Decode := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Finish Cr decode.

    If using threads, this funtion will wait until
    the Cr decoding thread has finished, then
    return it's return value back to the caller,
    otherwise it does nothing.  In either case the
    Cr channel will be decoded when it returns, or
    there was a problem.

*************************************************)

    Function JPEG_Decoder.Finish_Cr_Decode: Integer_Type;
      Const
        Title = 'JPEG_Decode.Finish_Cr_Decode';
      Var
        Thread_Return_Value: LongInt;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Threads}
        My_Result := Wait_Task_Finished( Cr_Thread, Thread_Return_Value );
        If My_Result = 0
          then
            My_Result := Thread_Return_Value;
       {$Else}
        My_Result := 0;
       {$EndIf}
       { Set the return code }
        Finish_Cr_Decode := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Decode Y samples.

    This function sets up the stream for decoding
    the Y channel samples, then passes it along
    to the Decode stream method for processing.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function JPEG_Decoder.Decode_Y_Samples( Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Decode_Y_Samples';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' starting for index', Component_Index );
       {$EndIf}
       { Decode and Write the samples }
        My_Result := Write_Y_Layer( Y_Stream, Component_Index );
       { Set the return code }
        Decode_Y_Samples := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Decode Cb samples.

    This function sets up the stream for decoding
    the Cb channel samples, then passes it along
    to the Decode stream method for processing.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function JPEG_Decoder.Decode_Cb_Samples( Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Decode_Cb_Samples';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Decode and Write the samples }
        My_Result := Write_Cb_Layer( Cb_Stream, Component_Index );
       { Set the return code }
        Decode_Cb_Samples := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Decode Cr samples.

    This function sets up the stream for decoding
    the Cr channel samples, then passes it along
    to the Decode stream method for processing.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function JPEG_Decoder.Decode_Cr_Samples( Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Decode_Cr_Samples';
      Var
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Decode and Write the samples }
        My_Result := Write_Cr_Layer( Cr_Stream, Component_Index );
       { Set the return code }
        Decode_Cr_Samples := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Write samples Y Cb Cr.

    This function takes the samples in the sample
    stream, performs any needed color-space
    conversion, then sends them out to the image.
    It returns zero if successful, otherwise an
    error code.

*************************************************)

    Function JPEG_Decoder.Write_Samples_YCbCr( Var Progress: Word ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Write_Samples_YCbCr';
      Var
       {$IfDef UseMemory}
        My_Samples: Sample_Array_Pointer;
       {$EndIf}
        Indexer: LongInt;
        My_Result: Integer_Type;
        My_X,
        My_Y,
        Progress_Update: Word;
        Sample: Sample_Block_Type;
        Output_Sample: Color_Map_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef UseMemory}
        My_Samples := Samples;
       {$Else}
       { Move to the beginning of the stream }
        My_Result := Sample_Stream.Reset;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Reset error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Reset error', My_Result );
             {$EndIf}
              Write_Samples_YCbCr := My_Result;
              Exit;
            End;
       {$EndIf} {UseMemory}
       { Set default return code }
        Write_Samples_YCbCr := 0;
       { Set up to start at the top left }
        My_X := 0;
        My_Y := 0;
       { Calculate how much to update the progress indicatior }
        Progress_Update := ( $FFFF - Progress ) div Image_Height;
       { Loop for all the expected samples }
        For Indexer := 1 to Samples_Expected do
          Begin
           {$IfDef Trace1}
            TWriteLnInt( Trace_File, Title + ': writing sample', Indexer );
           {$EndIf}
           {$IfDef UseMemory}
            Sample := My_Samples^[ Indexer ];
           {$Else}
           { Read in the sample }
            My_Result := Sample_Stream.Read_Block( Sample, SizeOf( Sample ) );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ': Read_Block error', My_Result );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'PicJpgCr.' + Title + ': Read_Block error', My_Result );
                 {$EndIf}
                  Write_Samples_YCbCr := My_Result;
                  Exit;
                End;
           {$EndIf} {UseMemory}
           {$IfDef Debug}
           { Check for mismatch }
            If ( Sample.Number <> Indexer )
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Sample count mismatch!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'PicJpgCr.' + Title + ': Sample count mismatch!', Decode_Error );
                 {$EndIf}
                  Write_Samples_YCbCr := Decode_Error;
                  Exit;
                End;
            If ( Sample.X_Value <> My_X )
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': X coordinate mismatch!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'PicJpgCr.'+ Title + ': X coordinate Mismatch!', Out_Of_Range );
                 {$EndIf}
                  Write_Samples_YCbCr := Out_Of_Range;
                  Exit;
                End;
            If ( Sample.Y_Value <> My_Y )
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Y coordinate mismatch!' );
                 {$EndIf}
                 {$IfDef ErrorDialog}
                  Error_Dialog( 'PicJpgCr.' + Title + ': Y coordinate Mismatch!', Out_Of_Range );
                 {$EndIf}
                  Write_Samples_YCbCr := Out_Of_Range;
                  Exit;
                End;
           {$EndIf} {Debug}
            Convert_ColorSpace_YCbCr( Sample, Output_Sample );
           { Hand off the pixel location and colors to the image }
            Write_Pixel( Succ( My_X ), Succ( My_Y ), Output_Sample.Red, Output_Sample.Blue, Output_Sample.Green, $FF );
           { Goto next pixel }
            Inc( My_X );
           { See if we hit the end of the line }
            If My_X >= Sample_Width
              then
                Begin
                 { Set everything up to restart on the next line }
                  My_X := 0;
                  Inc( My_Y );
                  Update_Progress( Progress, Progress_Update );
                 {$IfDef Faster}
                 { We can exit early if the remaining samples are below the image }
                  If My_Y > Image_Height
                    then
                      Begin
                       {$IfDef Trace1}
                        TWriteLn( Trace_File, Title + ' exiting, exceeded image height' );
                       {$EndIf}
                        Exit;
                      End;
                 {$EndIf} {Faster}
                End;
          End;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  JPEG decoder - Plot Pixel.

    This function writes the pixel out
    to the sample file.  It returns zero
    if successful, otherwise an error
    code.

***************************************)

    Function JPEG_Decoder.Plot_Pixel( X, Y: Word_Type; Value: LongInt; Update_Routine: Update_Routine_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Plot_Pixel';
      Var
       {$IfDef UseMemory}
        My_Samples: Sample_Array_Pointer;
       {$Else}
        Sample_Position: LongInt;
       {$EndIf}
        OutFile_Index: LongInt;
        Sample: Sample_Block_Type;
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting at (' + ToStr( X ) + ',' + ToStr( Y ) + ')' );
       {$EndIf}
       { Set default return code }
        Plot_Pixel := 0;
       { Exit if the coordinates are not in final image }
        If ( X > Image_Width ) or ( Y >= Image_Height )
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Unneeded sample!' );
             {$EndIf}
              Exit;
            End;
       { Calculate the pixel offset }
        OutFile_Index := Y; { Force Turbo Pascal to calculate with 32-bit precision }
        OutFile_Index := ( OutFile_Index * Sample_Width ) + X;
       {$IfDef UseMemory}
        My_Samples := Samples;
        Update_Routine( My_Samples^[ Succ( OutFile_Index ) ], Value );
        Sample := My_Samples^[ Succ( OutFile_Index ) ];
       {$Else}
       { Calculate the file offset }
        Sample_Position := OutFile_Index * SizeOf( Sample_Block_Type );
       { Update the component in the sample stream }
        My_Result := Sample_Stream.Update_Block( Sample_Position, Sample, SizeOf( Sample ), Update_Routine, Value );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' Update_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Update_Block error', My_Result );
             {$EndIf}
              Plot_Pixel := My_Result;
              Exit;
            End;
       {$EndIf} {UseMemory}
       {$IfDef Debug}
        If Sample.X_Value <> X
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' ERROR! X coordinate Mismatch!', X );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ' X coordinate Mismatch!', Out_Of_Range );
             {$EndIf}
              Plot_Pixel := Out_Of_Range;
              Exit;
            End;
        If Sample.Y_Value <> Y
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' ERROR! Y coordinate Mismatch!', Y );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ' Y coordinate Mismatch!', Out_Of_Range );
             {$EndIf}
              Plot_Pixel := Out_Of_Range;
              Exit;
            End;
       {$EndIf} {Debug}
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG decoder - Write Sample.

    This function writes one or more pixels out
    to the sample file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Write_Sample( X, Y, X_Width, Y_Height: Word_Type; Value: LongInt;
                                        Update_Routine: Update_Routine_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Write_Sample';
      Var
        My_Result: Integer_Type;
        X1,
        Y1,
        Calculate_X,
        Calculate_Y: Word_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting at (' + ToStr( X ) + ',' + ToStr( Y ) + ')' );
       {$EndIf}
       { Set default return code }
        Write_Sample := 0;
       { Write out a pixel in each needed row and column }
        For Y1 := 0 to Pred( Y_Height ) do
          Begin
            Calculate_Y := Y + Y1;
            For X1 := 0 to Pred( X_Width ) do
              Begin
                Calculate_X := X + X1;
               { Write out the pixel }
                My_Result := Plot_Pixel( Calculate_X, Calculate_Y, Value, Update_Routine );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace1}
                      TWriteLnInt( Trace_File, Title + ' exiting, Plot_Pixel error', My_Result );
                     {$EndIf}
                      Write_Sample := My_Result;
                      Exit;
                    End;
              End;
          End;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  JPEG decoder - Write Block.

    This function reads a block from the
    input stream, performs the
    calculations on it and outputs the
    result to the sample stream.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function JPEG_Decoder.Write_Block( Var In_Stream: IO_Stream_Type; X, Y, X_Width, Y_Height: Word_Type;
                                       Var Q_Table: Quantization_Table; Update_Routine: Update_Routine_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Write_Block';
      Var
        Vector: Vector_Structure;
        Row_Y,
        Base_X,
        Base_Y,
        Column_X,
        My_Result,
        Vector_Index: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting at (' + ToStr( X ) + ',' + ToStr( Y ) + ')' );
       {$EndIf}
       { Read in the vector block }
        My_Result := In_Stream.Read_Block( Vector, SizeOf( Vector ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Block error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Read_Block error', My_Result );
             {$EndIf}
              Write_Block := My_Result;
              Exit;
            End;
       {$IfDef Debug}
       { Check for valid block }
        If Vector.Identity <> ( Vector_Identifier - Vector.Number )
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Vector identity error', Vector.Number );
             {$EndIf}
              Write_Block := Out_Of_Range;
              Exit;
            End;
       {$EndIf} {Debug}
       { Multiply with the quantization array and reorder the vector }
        Calculate_Product_And_Reorder( Vector.Vector, Q_Table );
       { Next we perform the inverse Discrete Cosine Transformation step }
       {$IfDef FastIDCT}
        FCT_IDCT( Vector.Vector );
       {$Else}
        Normal_IDCT( Vector.Vector );
       {$EndIf}
       { Set the vector index for first of the 64 vectors }
        Vector_Index := 0;
       { For each row in of vector values... }
        For Row_Y := 0 to 7 do
          Begin
           { Calculate base row }
            Base_Y := Y + ( Row_Y * Y_Height );
           { For each column of vector values... }
            For Column_X := 0 to 7 do
              Begin
               { Calculate base column }
                Base_X := X + ( Column_X * X_Width );
               { Write out the value to the sample structure }
                My_Result := Write_Sample( Base_X, Base_Y, X_Width, Y_Height,
                                           Vector.Vector[ Vector_Index ], Update_Routine );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace1}
                      TWriteLnInt( Trace_File, Title + ' exiting, Write_Sample error', My_Result );
                     {$EndIf}
                      Write_Block := My_Result;
                      Exit;
                    End;
               { Change index for the next vector }
                Inc( Vector_Index );
              End;
          End;
       { Set the return code }
        Write_Block := 0;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  JPEG decoder - Write MCU.

    This function reads some blocks from
    the Input stream, performs the
    calculations on it and outputs the
    result to the sample stream.  It
    returns zero if successful, other-
    wise an error code.

***************************************)

    Function JPEG_Decoder.Write_MCU( Var In_Stream: IO_Stream_Type; Var Q_Table: Quantization_Table;
                                     X, Y, X_Width, Y_Height, V_MCU, H_MCU, V_Size, H_Size: Word_Type;
                                     Update_Routine: Update_Routine_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Write_MCU';
      Var
        X_Span,
        Y_Span,
        Base_X,
        Base_Y,
        My_Result: Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting for (' + ToStr( X ) + ',' + ToStr( Y ) + ')' );
       {$EndIf}
       { For all the vertical blocks do... }
        For Y_Span := 0 to Pred( V_MCU ) do
          Begin
            If Abandon
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ' exiting, lack of memory' );
                 {$EndIf}
                  Write_MCU := Out_Of_Memory;
                  Exit;
                End;
           { Calculate the Row }
            Base_Y := Y + ( Y_Span * V_Size );
           { For all the horizontal blocks do... }
            For X_Span := 0 to Pred( H_MCU ) do
              Begin
               { Calculate the column }
                Base_X := X + ( X_Span * H_Size );
               { Write the block out to the image }
                My_Result := Write_Block( In_Stream, Base_X, Base_Y, X_Width, Y_Height, Q_Table, Update_Routine );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace1}
                      TWriteLnInt( Trace_File, Title + ' exiting, Write_Block error', My_Result );
                     {$EndIf}
                      Write_MCU := My_Result;
                      Exit;
                    End;
              End;
          End;
       { Set the return code }
        Write_MCU := 0;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function: JPEG decoder - Write Y layer.

    This function writes out the y layer to the
    sample file.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Write_Y_Layer( Var In_Stream: IO_Stream_Type; Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Write_Y_Layer';
      Var
        My_Quantization_Table: Quantization_Table_Pointer;
        Update_Routine: Update_Routine_Type;
        Number_Of_Vertical_Blocks,
        Number_Of_Horizontal_Blocks: LongInt;
        My_Result: Integer_Type;
        X,
        Y,
        Base_X,
        Base_Y,
        X_Width,
        Y_Height,
        Vertical_MCU,
        Vertical_Size,
        Horizontal_MCU,
        Horizontal_Size: Word_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Flush the input stream and go back to the beginning }
        My_Result := In_Stream.Reset;
       { Check the result }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Goto_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Goto_Position error', My_Result );
             {$EndIf}
              Write_Y_Layer := My_Result;
              Exit;
            End;
       {$IfDef FreePascal}
        Update_Routine := @Update_Y_Sample;
       {$Else}
        Update_Routine := Update_Y_Sample;
       {$EndIf}
        My_Quantization_Table := @Quantization_Array[ Component_Array[ Component_Index ].Quantization_Table_Num ];
       { Get the info for the Y_layer }
        With Layer_Info[ Component_Index ] do
          Begin
            Number_Of_Vertical_Blocks := Vertical_Block_Amount;
            Number_Of_Horizontal_Blocks := Horizontal_Block_Amount;
            Vertical_Size := Vertical_Block_Size;
            Horizontal_Size := Horizontal_Block_Size;
            Vertical_MCU := Vertical_Sampling_Factor;
            Horizontal_MCU := Horizontal_Sampling_Factor;
           {$IfDef Trace1}
            TWriteLnInt( Trace_File, Title + ':  Number of vertical blocks is', Number_Of_Vertical_Blocks );
            TWriteLnInt( Trace_File, Title + ':  Vertical size is', Vertical_Size );
            TWriteLnInt( Trace_File, Title + ':  Vertical_MCU is', Vertical_MCU );
            TWriteLnInt( Trace_File, Title + ':  Max_Vertical_Sample', Max_Vertical_Sample );
            TWriteLnInt( Trace_File, Title + ':  Number of horizontal blocks is', Number_Of_Horizontal_Blocks );
            TWriteLnInt( Trace_File, Title + ':  Horizontal size is', Horizontal_Size );
            TWriteLnInt( Trace_File, Title + ':  Horizontal_MCU is ', Horizontal_MCU );
            TWriteLnInt( Trace_File, Title + ':  Max_Horizontal_Sample', Max_Horizontal_Sample );
           {$EndIf}
          End;
       { Calculate the widths }
        X_Width := Horizontal_Size div 8;
        Y_Height := Vertical_Size div 8;
       { For the rows of samples do... }
        For Y := 0 to Pred( Number_Of_Vertical_Blocks div Vertical_MCU ) do
          Begin
            If Abandon
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ' exiting, lack of memory' );
                 {$EndIf}
                  Write_Y_Layer := Out_Of_Memory;
                  Exit;
                End;
           { Calculate the base Y:  The beginning row of the block }
            Base_Y := Y * Vertical_MCU * Vertical_Size;
           { For the columns of samples do... }
            For X := 0 to Pred( Number_Of_Horizontal_Blocks div Horizontal_MCU ) do
              Begin
               { Calculate the base X:  The beginning column of the block }
                Base_X := X * Horizontal_MCU * Horizontal_Size;
               { Decode the sample block }
                My_Result := Write_MCU( In_Stream, My_Quantization_Table^, Base_X, Base_Y, X_Width, Y_Height,
                                        Vertical_MCU, Horizontal_MCU, Vertical_Size, Horizontal_Size, Update_Routine );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace1}
                      TWriteLnInt( Trace_File, Title + ' exiting, Write_MCU error', My_Result );
                     {$EndIf}
                      Write_Y_Layer := My_Result;
                      Exit;
                    End;
              End;
          End;
       { Set the return code }
        Write_Y_Layer := 0;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function: JPEG decoder - Write Cb layer.

    This function writes out the Cb layer to the
    sample file.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Write_Cb_Layer( Var In_Stream: IO_Stream_Type; Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Write_Cb_Layer';
      Var
        My_Quantization_Table: Quantization_Table_Pointer;
        Update_Routine: Update_Routine_Type;
        Number_Of_Vertical_Blocks,
        Number_Of_Horizontal_Blocks: LongInt;
        My_Result: Integer_Type;
        X,
        Y,
        Base_X,
        Base_Y,
        X_Width,
        Y_Height,
        Vertical_MCU,
        Vertical_Size,
        Horizontal_MCU,
        Horizontal_Size: Word_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Flush the input stream and go back to the beginning }
        My_Result := In_Stream.Reset;
       { Check the result }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Goto_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Goto_Position error', My_Result );
             {$EndIf}
              Write_Cb_Layer := My_Result;
              Exit;
            End;
       {$IfDef FreePascal}
        Update_Routine := @Update_Cb_Sample;
       {$Else}
        Update_Routine := Update_Cb_Sample;
       {$EndIf}
        My_Quantization_Table := @Quantization_Array[ Component_Array[ Component_Index ].Quantization_Table_Num ];
       { Get the info for the Y_layer }
        With Layer_Info[ Component_Index ] do
          Begin
            Number_Of_Vertical_Blocks := Vertical_Block_Amount;
            Number_Of_Horizontal_Blocks := Horizontal_Block_Amount;
            Vertical_Size := Vertical_Block_Size;
            Horizontal_Size := Horizontal_Block_Size;
            Vertical_MCU := Vertical_Sampling_Factor;
            Horizontal_MCU := Horizontal_Sampling_Factor;
           {$IfDef Trace1}
            TWriteLnInt( Trace_File, Title + ':  Number of vertical blocks is', Number_Of_Vertical_Blocks );
            TWriteLnInt( Trace_File, Title + ':  Vertical size is', Vertical_Size );
            TWriteLnInt( Trace_File, Title + ':  Max_Vertical_Sample', Max_Vertical_Sample );
            TWriteLnInt( Trace_File, Title + ':  Vertical_MCU is', Vertical_MCU );
            TWriteLnInt( Trace_File, Title + ':  Number of horizontal blocks is', Number_Of_Horizontal_Blocks );
            TWriteLnInt( Trace_File, Title + ':  Horizontal size is', Horizontal_Size );
            TWriteLnInt( Trace_File, Title + ':  Max_Horizontal_Sample', Max_Horizontal_Sample );
            TWriteLnInt( Trace_File, Title + ':  Horizontal_MCU is ', Horizontal_MCU );
           {$EndIf}
          End;
       { Calculate the widths }
        X_Width := Horizontal_Size div 8;
        Y_Height := Vertical_Size div 8;
       { For the rows of samples do... }
        For Y := 0 to Pred( Number_Of_Vertical_Blocks div Vertical_MCU ) do
          Begin
            If Abandon
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ' exiting, lack of memory' );
                 {$EndIf}
                  Write_Cb_Layer := Out_Of_Memory;
                  Exit;
                End;
           { Calculate the base Y:  The beginning row of the block }
            Base_Y := Y * Vertical_MCU * Vertical_Size;
           { For the columns of samples do... }
            For X := 0 to Pred( Number_Of_Horizontal_Blocks div Horizontal_MCU ) do
              Begin
               { Calculate the base X:  The beginning column of the block }
                Base_X := X * Horizontal_MCU * Horizontal_Size;
               { Decode the sample block }
                My_Result := Write_MCU( In_Stream, My_Quantization_Table^, Base_X, Base_Y, X_Width, Y_Height,
                                        Vertical_MCU, Horizontal_MCU, Vertical_Size, Horizontal_Size, Update_Routine );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace1}
                      TWriteLnInt( Trace_File, Title + ' exiting, Write_MCU error', My_Result );
                     {$EndIf}
                      Write_Cb_Layer := My_Result;
                      Exit;
                    End;
              End;
          End;
       { Set return code }
        Write_Cb_Layer := 0;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function: JPEG decoder - Write Cr layer.

    This function writes out the Cr layer to the
    sample file.  It returns zero if successful,
    otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Write_Cr_Layer( Var In_Stream: IO_Stream_Type; Component_Index: Word_Type ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Write_Cr_Layer';
      Var
        My_Quantization_Table: Quantization_Table_Pointer;
        Update_Routine: Update_Routine_Type;
        Number_Of_Vertical_Blocks,
        Number_Of_Horizontal_Blocks: LongInt;
        My_Result: Integer_Type;
        X,
        Y,
        Base_X,
        Base_Y,
        X_Width,
        Y_Height,
        Vertical_MCU,
        Vertical_Size,
        Horizontal_MCU,
        Horizontal_Size: Word_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Flush the input stream and go back to the beginning }
        My_Result := In_Stream.Reset;
       { Check the result }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Goto_Position error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Goto_Position error', My_Result );
             {$EndIf}
              Write_Cr_Layer := My_Result;
              Exit;
            End;
       {$IfDef FreePascal}
        Update_Routine := @Update_Cr_Sample;
       {$Else}
        Update_Routine := Update_Cr_Sample;
       {$EndIf}
        My_Quantization_Table := @Quantization_Array[ Component_Array[ Component_Index ].Quantization_Table_Num ];
       { Get the info for the Y_layer }
        With Layer_Info[ Component_Index ] do
          Begin
            Number_Of_Vertical_Blocks := Vertical_Block_Amount;
            Number_Of_Horizontal_Blocks := Horizontal_Block_Amount;
            Vertical_Size := Vertical_Block_Size;
            Horizontal_Size := Horizontal_Block_Size;
            Vertical_MCU := Vertical_Sampling_Factor;
            Horizontal_MCU := Horizontal_Sampling_Factor;
           {$IfDef Trace1}
            TWriteLnInt( Trace_File, Title + ':  Number of vertical blocks is', Number_Of_Vertical_Blocks );
            TWriteLnInt( Trace_File, Title + ':  Vertical size is', Vertical_Size );
            TWriteLnInt( Trace_File, Title + ':  Vertical_MCU is', Vertical_MCU );
            TWriteLnInt( Trace_File, Title + ':  Max_Vertical_Sample', Max_Vertical_Sample );
            TWriteLnInt( Trace_File, Title + ':  Number of horizontal blocks is', Number_Of_Horizontal_Blocks );
            TWriteLnInt( Trace_File, Title + ':  Horizontal size is', Horizontal_Size );
            TWriteLnInt( Trace_File, Title + ':  Horizontal_MCU is ', Horizontal_MCU );
            TWriteLnInt( Trace_File, Title + ':  Max_Horizontal_Sample', Max_Horizontal_Sample );
           {$EndIf}
          End;
       { Calculate the widths }
        X_Width := Horizontal_Size div 8;
        Y_Height := Vertical_Size div 8;
       { For the rows of samples do... }
        For Y := 0 to Pred( Number_Of_Vertical_Blocks div Vertical_MCU ) do
          Begin
            If Abandon
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ' exiting, lack of memory' );
                 {$EndIf}
                  Write_Cr_Layer := Out_Of_Memory;
                  Exit;
                End;
           { Calculate the base Y:  The beginning row of the block }
            Base_Y := Y * Vertical_MCU * Vertical_Size;
           { For the columns of samples do... }
            For X := 0 to Pred( Number_Of_Horizontal_Blocks div Horizontal_MCU ) do
              Begin
               { Calculate the base X:  The beginning column of the block }
                Base_X := X * Horizontal_MCU * Horizontal_Size;
               { Decode the sample block }
                My_Result := Write_MCU( In_Stream, My_Quantization_Table^, Base_X, Base_Y, X_Width, Y_Height,
                                        Vertical_MCU, Horizontal_MCU, Vertical_Size, Horizontal_Size, Update_Routine );
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace1}
                      TWriteLnInt( Trace_File, Title + ' exiting, Write_MCU error', My_Result );
                     {$EndIf}
                      Write_Cr_Layer := My_Result;
                      Exit;
                    End;
              End;
          End;
       { Set return code }
        Write_Cr_Layer := 0;
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Decode JPEG file.

    This function goes though the file, reading
    all the JPEG segments and dishing them out to
    the JPEG decoder routines.  It returns zero
    if successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Decode_JPEG_File( Var Progress: Word ): Integer_Type;
      Const
        Title = 'JPEG_Decoder.Decode_JPEG_File';
      Var
        My_Result: Integer_Type;
        JPEG_Heading: JPEG_Header;
        JPEG_Segment: JPEG_Segment_Type;
        Done: Boolean;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Decode_JPEG_File := 0;
       { Read the header }
        My_Result := In_File.Read_Block( JPEG_Heading, SizeOf( JPEG_Heading ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Block(1) error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJPGCr.' + Title + ': Read_Block(1) error', My_Result );
             {$EndIf}
              Decode_JPEG_File := My_Result;
              Exit;
            End;
       { Check header }
        With JPEG_Heading do
          If ( Value1 <> $FF ) or ( Value2 <> SOI )
            then
              Begin
               {$IfDef Trace1}
                TWriteLn( Trace_File, Title + ' exiting, Invalid JPEG_Header!' );
               {$EndIf}
                Decode_JPEG_File := Unsupported_Format;
                Exit;
              End;
        Encoding_Style := JPEG;
       { We start looping to get all the blocks }
        Done := False;
        While ( not Done ) and ( My_Result = 0 ) do
          Begin
            Update_Progress( Progress, 1 );
           { Get the block identifier }
            My_Result := In_File.Read_Block( JPEG_Segment, SizeOf( JPEG_Segment ) );
            If My_Result <> 0
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLnInt( Trace_File, Title + ' exiting, Read_Block(2) error', My_Result );
                 {$EndIf}
                  Case My_Result of
                    100:
                      Decode_JPEG_File := 0;
                    else
                      Decode_JPEG_File := My_Result;
                  End; {case}
                  Exit;
                End;
           { Check block identity }
            If JPEG_Segment.Identifier <> $FF
              then
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ' exiting, Invalid JPEG_Segment!' );
                 {$EndIf}
                  Decode_JPEG_File := Unsupported_Format;
                  Exit;
                End;
           { Handle the block depending on the type }
            Case JPEG_Segment.Segment_Type of
              TEM:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Temporary block encountered!' );
                 {$EndIf}
                End;
              RST0 .. RST7: { These should never be encountered here! }
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Error! Restart encountered!' );
                 {$EndIf}
                  Decode_JPEG_File := Unsupported_Format;
                  Exit;
                End;
              SOS:
                Case ImageType of
                  BaseLine_DCT:
                    My_Result := Read_SOS_BaseLine( Progress );
                  Progressive_DCT:
                    My_Result := Read_SOS_Progressive( Progress );
                  else
                    My_Result := Unsupported_Format;
                End;
              SOF0:
                My_Result := Read_SOF0_Block;
              SOF2:
                My_Result := Read_SOF2_Block;
              DHT:
                My_Result := Read_DHT_Block;
              DQT:
                My_Result := Read_DQT_Block;
              APP0:
                My_Result := Read_APP0_Block;
              DRI:
                My_Result := Read_Restart_Value;
              EOI:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': End of Image encountered!' );
                 {$EndIf}
                  Done := True;
                End;
              SOF1:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Encoding is Extended sequential DCT, Huffman coding' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF3:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Encoding is LossLess sequential Huffman coding' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF5:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Encoding is Differential sequential DCT huffman' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF6:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Differential progressive DCT huffman' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF7:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Differential lossless sequential huffman' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF9:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Extended sequential DCT arithmetic' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF10:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Progressive DCT arithmetic' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF11:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Lossless sequential arithmetic' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF13:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Differential sequential DCT arithmetic' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF14:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Differential progressive DCT arithmetic' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              SOF15:
                Begin
                 {$IfDef Trace1}
                  TWriteLn( Trace_File, Title + ': Differential lossless sequential arithmetic' );
                 {$EndIf}
                  My_Result := Unfinished;
                End;
              COM:
                My_Result := Read_Comment;
              else
                Begin
                 { Read the block }
                  My_Result := Read_JPEG_Block;
                  If My_Result <> 0
                    then
                      Begin
                       {$IfDef Trace1}
                        TWriteLnInt( Trace_File, Title + ' exiting, Read_JPEG_Block error', My_Result );
                       {$EndIf}
                        Decode_JPEG_File := My_Result;
                        Exit;
                      End;
                 { Set data type }
                  Data_Type := JPEG_Segment.Segment_Type;
                 { Decode the block }
                  My_Result := Decode_JPEG_Block;
                End;
            End; {case}
          End;
       { Set result type }
        Case My_Result of
          100:
            Decode_JPEG_File := 0;
          else
            Decode_JPEG_File := My_Result;
        End; {case}
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read Restart Value.

    This function attempts to read in the restart
    interval values.  The an interval value of
    zero will disable the restart intervals for
    the scans that follow.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_Restart_Value: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_Restart_Value';
      Var
        My_Result: Integer_Type;
        Block_Size: Word;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Read in the block }
        My_Result := In_File.Read_Word( Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Read_Word error', My_Result );
             {$EndIf}
              Read_Restart_Value := My_Result;
              Exit;
            End;
       { Verify value is correct }
        If Block_Size <> 4
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Error, invalid value:', Block_Size );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( Title + ': Error!  Size is wrong!', Out_Of_Range );
             {$EndIf}
              Read_Restart_Value := Out_Of_Range;
              Exit;
            End;
       { Read the restart interval value }
        My_Result := In_File.Read_Word( Restart_Interval );
       { Set the return code }
        Read_Restart_Value := My_Result;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Allocate image.

    This method must be overridden.

*************************************************)

    Function JPEG_Decoder.Allocate_Image( Width, Height: Word ): Integer_Type;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, 'JPEG_Decoder.Allocate_Image called' );
       {$EndIf}
        Allocate_Image := Invalid_Function;
      End;

(*************************************************

  Procedure:  JPEG Decoder - Write Pixel.

    This method must be overridden.

*************************************************)

    Procedure JPEG_Decoder.Write_Pixel( X, Y: LongInt; Red, Blue, Green, Alpha: Byte );
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, 'JPEG_Decoder.Write_Pixel called' );
       {$EndIf}
      End;

(*************************************************

  Function:  JPEG Decoder - Read SOF 2 block.

    This function reads and decodes a SOF 2 block
    from the input file.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function JPEG_Decoder.Read_SOF2_Block: Integer_Type;
      Const
        Title = 'JPEG_Decoder.Read_SOF2_Block';
      Var
        Block_Count: LongInt;
        My_Result: Integer_Type;
        My_Block_Size,
        Component_Size: Word;
      Begin
       {$IfDef Trace1}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        Read_SOF2_Block := 0;
       { Read the block size }
        My_Result := In_File.Read_Word( My_Block_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( My_Block_Size ) error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
       { Set the block count and adjust }
        Block_Count := My_Block_Size - 2;
        If Block_Count < 6
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, invalid block size', My_Block_Size );
             {$EndIf}
              Read_SOF2_Block := Invalid_Format;
              Exit;
            End;
       { Read the precision byte }
        My_Result := In_File.Read_Byte( Precision );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Precision ) error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
       { Adjust for the precision byte }
        Dec( Block_Count );
       { Check for valid precision value }
        If not ( Precision in [ 8, 12, 16 ] )
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Precision not supported', Precision );
             {$EndIf}
              Read_SOF2_Block := Unsupported_Format;
              Exit;
            End;
       { Get the actual image height }
        My_Result := In_File.Read_Word( Image_Height );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( Image_Height ) error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
       { Make sure it's valid }
        If Image_Height = 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Image_Height size error!' );
             {$EndIf}
              Read_SOF2_Block := Out_Of_Range;
              Exit;
            End;
       { Adjust the count }
        Dec( Block_Count, 2 );
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Image height is', Image_Height );
       {$EndIf}
       { Get the actual image width }
        My_Result := In_File.Read_Word( Image_Width );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Word( Image_Width ) error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
       { Make sure it's valid too }
        If Image_Width = 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Image_Width size error!' );
             {$EndIf}
              Read_SOF2_Block := Out_Of_Range;
              Exit;
            End;
       { Adjust the count }
        Dec( Block_Count, 2 );
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Image width is', Image_Width );
       {$EndIf}
       { Attempt to allocate memory for the image }
        My_Result := Allocate_Image( Image_Width, Image_Height );
       { If we can't get memory, we're finished!  No use in continuing }
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Allocate_Image error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
       { Calculate the dimensions in necessary blocks }
        Width_Blocks := ( Image_Width + 7 ) div 8;
        Height_Blocks := ( Image_Height + 7 ) div 8;
       { Calculate the number of samples we must expect }
        Samples_Expected := Width_Blocks; { This line forces Turbo Pascal to use 32 bit math for the calculations }
        Samples_Expected := ( Samples_Expected * Height_Blocks ) * 64;
       { Calculate the width used for holding the samples }
        Sample_Width := Width_Blocks * 8;
       { Let's start initializing the Unified_Samples file now }
        My_Result := Start_Unified_Initialize( Samples_Expected );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ': Start_Unified_Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'PicJpgCr.' + Title + ': Start_Unified_Initialize error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
       { Finally read in the image component amount - Usually 1 for B/W, 3 for color }
        My_Result := In_File.Read_Byte( Components );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Byte( Components) error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ': Number of components in frame is', Components );
       {$EndIf}
       { Adjust the count }
        Dec( Block_Count, 1 );
       { Make sure we have enough array space to handle the components }
        If Components > Max_Components
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Too many components!' );
             {$EndIf}
              Read_SOF2_Block := Unsupported_Format;
              Exit;
            End;
       { Calculate the size of the required array }
        Component_Size := Components;
        Component_Size := Component_Size * SizeOf( Component_Structure );
       { The size of the array should match the amount of bytes left in the block }
        If Block_Count <> Component_Size
          then
            Begin
             {$IfDef Trace1}
              TWriteLn( Trace_File, Title + ' exiting, Block size mismatch!' );
             {$EndIf}
              Read_SOF2_Block := Out_Of_Range;
              Exit;
            End;
       { Now we read in the component values }
        My_Result := In_File.Read_Block( Component_Array, Component_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace1}
              TWriteLnInt( Trace_File, Title + ' exiting, Read_Block error', My_Result );
             {$EndIf}
              Read_SOF2_Block := My_Result;
              Exit;
            End;
        My_Result := Get_Max_Sampling_Factor;
       { And return the error code }
        Read_SOF2_Block := My_Result;
       { Set the image type }
        ImageType := Progressive_DCT;
       {$IfDef Trace1}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Test IDCT.

    This procedure runs a test on the
    IDCT procedure to ensure that it's
    working correctly.  It will halt the
    program if there is a problem.

***************************************)

    Procedure Test_IDCT;
      Const
        Title = 'Test_IDCT';
        Matrix1: Vector_Array_Type = ( -416, -33, -60, 32, 48, -40, 0, 0,
                                       0, -24, -56, 19, 26, 0, 0, 0,
                                       -42, 13, 80, -24, -40, 0, 0, 0,
                                       -42, 17, 44, -29, 0, 0, 0, 0,
                                       18, 0, 0, 0, 0, 0, 0, 0,
                                       0, 0, 0, 0, 0, 0, 0, 0,
                                       0, 0, 0, 0, 0, 0, 0, 0,
                                       0, 0, 0, 0, 0, 0, 0, 0 );
        Matrix2: Vector_Array_Type = ( -66, -63, -71, -68, -56, -65, -68, -46,
                                       -71, -73, -72, -46, -20, -41, -66, -57,
                                       -70, -78, -68, -17, 20, -14, -61, -63,
                                       -63, -73, -62, -8, 27, -14, -60, -58,
                                       -58, -65, -61, -27, -6, -40, -68, -50,
                                       -57, -57, -64, -58, -48, -66, -72, -47,
                                       -53, -46, -61, -74, -65, -63, -62, -45,
                                       -47, -34, -53, -74, -60, -47, -47, -41 );
      Var
        Test_Matrix: Vector_Array_Type;
        Indexer: Word_Type;
        Match: Boolean;
      Begin
       {$IfDef Trace3}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set up for the test }
        Test_Matrix := Matrix1;
       { Do the normal IDCT }
        Normal_IDCT( Test_Matrix );
       { Look for descrepency in matrix }
        Match := True;
        For Indexer := 0 to 63 do
          If Test_Matrix[ Indexer ] <> Matrix2[ Indexer ]
            then
              Match := False;
       { Show error if not identical }
        If not Match
          then
            Begin
             {$IfDef Trace3}
              TWriteLn( Trace_File, Title + '*** Result mismatched! ***' );
             {$EndIf}
              Write_Vector( Test_Matrix );
              Write_Vector( Matrix2 );
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PicJpgCr.' + Title + ' *** Result( 1 ) mismatched! ***', Out_Of_Range );
             {$EndIf}
              RunError( Out_Of_Range );
            End;
       { Set up for the second test }
        Test_Matrix := Matrix1;
       { Use the fast IDCT }
        FCT_IDCT( Test_Matrix );
       { Look for descrepency in matrix }
        Match := True;
        For Indexer := 0 to 63 do
          If Abs( Test_Matrix[ Indexer ] - Matrix2[ Indexer ] ) > Margin_Of_Error
            then
              Match := False;
       { Show error, if not to tolerances }
        If not Match
          then
            Begin
             {$IfDef Trace3}
              TWriteLn( Trace_File, Title + '*** Result mismatched! ***' );
             {$EndIf}
              Write_Vector( Test_Matrix );
              Write_Vector( Matrix2 );
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'PicJpgCr.' + Title + ' *** Result( 2 ) mismatched! ***', Out_Of_Range );
             {$EndIf}
              RunError( Out_Of_Range );
            End;
       {$IfDef Trace3}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up trace file if necessary.
    Verify the block sizes are correct.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'PicJpgCr starting' );
   {$EndIf}
   {$IfDef TraceAll}
    TSetup( Trace_File, 'PicJpgCr.Txt', 'Unit starting' );
   {$EndIf}
   { Verify that the structures are the right sizes }
    If SizeOf( Color_Map_Type ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Color_Map_Type size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDoneInt( Trace_File, 'Color_Map_Type size error', SizeOf( Color_Map_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: Color_Map_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( APP_Block ) <> 14
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'APP_Block size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDoneInt( Trace_File, 'APP_Block size error', SizeOf( APP_Block ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: APP_block size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( JPEG_Header ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'JPEG_Header size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDoneInt( Trace_File, 'JPEG_Header size error', SizeOf( JPEG_Header ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: JPEG_Header size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( JPEG_Segment_Type ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'JPEG_Segment_Type size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDoneInt( Trace_File, 'JPEG_Segment_Type size error', SizeOf( JPEG_Segment_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: JPEG_Segment_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Component_Structure ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Component_Structure size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDoneInt( Trace_File, 'Component_Structure size error', SizeOf( Component_Structure ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: Component_Structure size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( Component_Data_Type ) <> 2
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Component_Data_Type size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDoneInt( Trace_File, 'Component_Data_Type size error', SizeOf( Component_Data_Type ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: Component_Data_Type size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( SOS_Trailing_Block ) <> 3
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'SOS_Trailing_Block size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDoneInt( Trace_File, 'SOS_Trailing_Block size error', SizeOf( SOS_Trailing_Block ) );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: SOS_Trailing_Block size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   { It's inportant that these two types be the same size }
    If SizeOf( Matrix_Type ) <> SizeOf( Vector_Array_Type )
      then
        Begin
         {$IfDef PTrace}
          WriteOut( 'Matrix_Type & Vector_Array_Type size error!' );
         {$EndIf}
         {$IfDef TraceAll}
          TDone( Trace_File, 'Matrix & vector size error!' );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'PicJpgCr: Matrix & vector size error', Invalid_Structure );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Debug}
   { Perform various tests to see if the procedures are working correctly }
    Test_IDCT;
   {$EndIf}
   {$IfDef TraceAll}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'PicJpgCr started' );
   {$EndIf}
  End.


