(*****************************************************************************

  Sound Base
    Unit version 1.40

  This unit contains various structures and routines that are shared between
    some of the sound units.

  Purpose:
    Contains various routines common to the sound units to make code upkeep
    and alteration easier.

  How it works:
    This unit is primarily designed to contain the basic structure for the
    sound sytem object.  For these object to be used, certain methods
    must be conpleted.

  Features:
    Not limited to playing a single instance of a sound sample at the same
      time.
    Supports 7.1 surround sound internally, but is limited by the ability of
      the sound driver to deliver the full benefits.
    Adds support for doppler variations due to temperature and common
      transmission mediums. (water, air, space)

  Limitations:
    Too much concurrent frequency changes can slow down performance.
    Does not currently have provisions for arrival offset between the closest
      ear and the furthest. (Only for headset mode)
    Does not currently have provisions for sound muffling in the furthest ear.
      (Only in headset mode)
    Does not currently have provisions for arrival delay. (Delay due to
       distance of object from viewer)
    The default version of Load_Wave_Internal only supports uncompressed
      samples.

  Authors:
    Paul Renaud - 2016-2024.

  Dedication:
    To the memory of St. Frances De Seles.

  Versions:
     1.00 - Original version derived from OS/2 Sound unit.
     1.10 - Updated code to use more vector math and reduce code size.
     1.11 - Updated code for tracing.
     1.12 - Various tweaks for smaller code.
     1.20 - Minor assembler changes for faster code.
     1.21 - Changes to increase speed.
     1.22 - Code adjustments to eliminate use of time consuming divide
            instruction where possible & other improvements.
     1.23 - New optimizations and added Arm32 assembler code.
     1.24 - Various other alterations and improvements.
     1.25 - Fixed Arm assembler code bug & other enhancements.
     1.26 - Tweaked AMD 64-bit code.
     1.30 - Changed AMD 64-bit code and added Arm64 assembler code.
     1.31 - Optimized Arm64 assembler code.
     1.32 - More optimizing of AMD 64-bit assembler code.
     1.40 - Complete revision of resampling code.

  Compilers:
    Virtual Pascal versions 2+
    FreePascal versions 3.2+
    Speed Pascal versions 1.5+

  Platforms:
    IBM OS/2, EComStation
    Linux ARM(32/64), Intel(32/64)
    Possibly others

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

Unit SoundBse;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
      FastMath,
      Semaphor;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

    Const
     { These are defined error codes }
      Memory_Array_Full = 1001;

     { This is used internally }
      Identity = 348575766;

     { This value represented the desired number of channels }
      Default_Channels = 8;  { This value shouldn't be greater than 8 }

     { This defines the maximum amount of sounds to mix at the same time }
      Max_Mixes = 8;

     { This defines the speed of sound in air at 0 degrees Celcius }
      Speed_Of_Sound_In_Air = 331.3; {m/s}

     { This defines the speed of sound in water at 0 degrees Celcius }
      Speed_Of_Sound_In_Water = 1403.0; {m/s}

     { This defines the speed of sound in space at 0 degress Celcius }
      Speed_Of_Sound_In_Space = 0.0; {m/s}

     { These are the mode values }
      DS3DMode_Normal = 0;
      DS3DMode_HeadRelative = 1;
      DS3DMode_Disable = 2;

     { These values help with the sound channel calculations }
        { Note that for headset mode, it should be 70, 120
          While with speaker mode, it should be more like 60, 90 }
      Direction_Inside_Cone = 60;   { This value is Degrees, it must be between 0 and Direction_Outside_Cone }
      Direction_Outside_Cone = 90;  { This value is in Degrees, it must be between 0 and 180 }

     { This switch alters the resampling system to blend extra channels together }
      Blend_Extra_Channels: Boolean = True;

    Type
     {$IfDef VirtualPascal}
      LongWord = Cardinal;
     {$EndIf}

     { This defines various stages of sound elements }
      Status_Type = ( Empty, Mixing, Purging );

     { This holds the volume levels for the channels - DO NOT CHANGE! }
      Volume_Array_Type = packed Array[ 1 .. Default_Channels ] of Byte;
      Volume_Array_Pointer = ^Volume_Array_Type;

      Buffer2_Pointer = ^Buffer2_Type;

     { This holds the data needed for the stream mixer }
      Mixer_Element_Type = Record
                             Where,
                             Buffer: Pointer;
                             Originator: Buffer2_Pointer;
                             Volume: Volume_Array_Pointer;
                             Sample_Offset,
                             Frequency_Ratio: Double;
                             Size,
                             Amount_Left: LongWord;
                             Status: Status_Type;
                             Loop: Boolean;
                           End;

     { This defines the mixer structure }
      Mixer_Structure_Type = Array[ 0 .. Max_Mixes ] of Mixer_Element_Type;

     { This type defines the method of calculating distance volume }
      Distance_Calculation_Type = ( Linear, Inverse, Exponent );

     { This defines the sound medium }
      Sound_Medium_Type = ( Air, Water, Space );

     { This type defines the values returned by Get_Listener_Parameters }
      Data_Listener_Type = Record
                             Doppler_Factor,
                             Distance_Factor,
                             Roll_Off_Factor,
                             Sound_Velocity_In_Medium: My_Real_Type;
                             Position,
                             Velocity,
                             Orientation_Top,
                             Orientation_Front: Vector_3D_Type;
                             Distance_Calculation: Distance_Calculation_Type;
                             Sound_Medium: Sound_Medium_Type;
                             Temperature: Integer;
                           End;

     { This type defines the values returned by Get_Parameters }
      Data_3D_Type = Record
                       Position,
                       Velocity,
                       Orientation: Vector_3D_Type;
                       Minimum_Distance,
                       Maximum_Distance: My_Real_Type;
                       Mode,
                       Inside_Cone_Angle,
                       Outside_Cone_Angle: LongWord;
                       Cone_Outside_Volume: LongInt;
                     End;

     { This structure holds any resample info }
      Resample_Record_Type = Record
                               Samples: ^Byte;
                               Length: LongWord;
                               Bits_Per_Sample,
                               Samples_Per_Second: LongInt;
                               Channels: Byte;
                             End;

     { This is the data structure that stores the sound buffer }
      Buffer2_Type = Object( Semaphore_Object_Type )
                       Samples: ^Byte;
                       Data3D: Data_3D_Type;
                       Length,
                       Frequency_Value: LongWord;
                       Length_In_MS,
                       Bits_Per_Sample,
                       Samples_Per_Second: LongInt;
                       Wave_Format: Word;
                       Channels: Byte;
                       Type3D: Boolean;
                       Resample: Resample_Record_Type;
                       Volume_Array: Volume_Array_Type;
                       Constructor Start( Var My_Result: LongInt );
                       Destructor Finish;
                       Function DestroyBuffer: LongInt;
                     End;

     { This defines the base type for the primary buffer }
      Primary_Buffer_Type = Object( Semaphore_Object_Type )
                              Current_Channels: Byte;
                              Current_Bits_Per_Sample: Word;
                              Current_Samples_Per_Second: LongInt;
                              Listener_Data: Data_Listener_Type;
                              Mixer: Mixer_Structure_Type;
                              Constructor Start( Var My_Result: LongInt );
                              Destructor Finish;
                              Function Calculate_3D_Sound( Var Sound: Buffer2_Type ): LongInt; virtual;
                              Function Calculate_Doppler_Effect( Var Sound: Buffer2_Type;
                                                                 Var Result_Ratio: Double ): LongInt; virtual;
                              Function Create3DBuffer( Var Sound: Buffer2_Type ): LongInt; virtual;
                              Function CreateBuffer( Var Sound: Buffer2_Type ): LongInt; virtual;
                              Function Invalid_Structure: Boolean;
                              Function Load_Wave( Var Sound: Buffer2_Type; FileName: String;
                                                  Buffer3D: Boolean ): LongInt; virtual;
                              Function Load_Wave_Internal( Var Sound: Buffer2_Type; FileName: String ): LongInt; virtual;
                              Function Start_Sound( Var Sound: Buffer2_Type; Looping: Boolean ): LongInt; virtual;
                              Function Start_Sound_Internal( Var Sound: Buffer2_Type; Looping: Boolean ): LongInt; virtual;
                              Function Stop_Sound( Var Sound: Buffer2_Type ): LongInt; virtual;
                              Function Stop_Sound_Internal( Var Sound: Buffer2_Type ): LongInt; virtual;
                              Function Valid_Structure: Boolean;
                             Private
                              ID: LongWord;
                            End;

(***************************************

  Function:  Calculate bytes per sample.

    This function calculates how many
    bytes are needed based on how many
    bits of data.

***************************************)

    Function Calculate_Bytes_Per_Sample( Bits_Per_Sample: Byte ): Byte;

(***************************************

  Procedure:  Mix it 8 bit.

    This procedure mixes the 8 bit
    streams together properly into the
    buffer.  It also takes care of
    looping for the stream if necessary.

***************************************)

    Procedure Mix_It8( Core_Buffer: Pointer; Buffer_Size: LongWord; Var Mixer: Mixer_Structure_Type; Channels: LongWord );

(***************************************

  Procedure:  Mix it 16 bit.

    This procedure mixes the 16 bit
    streams together properly into the
    buffer.  It also takes care of
    looping for the stream if necessary.

***************************************)

    Procedure Mix_It16( Core_Buffer: Pointer; Buffer_Size: LongWord; Var Mixer: Mixer_Structure_Type; Channels: LongWord );

{----------------------------------------------------------------------------}

  Implementation

   { Generates additional optimized code }
    {$UnDef Optimize}
    {$Define Optimize}

   { Generates additional debugging code }
    {$UnDef Trace}
    {$Define noTrace}

   { Generates additional debugging code }
    {$Define noErrorDialog}

   { Generates special corruption prevention code }
    {$UnDef MixSemaphore}
    {$Define MixSemaphore}

   { Bypass compiler bug }
    {$IfDef FreePascal}
     {$Define HasBug}
    {$EndIf}

    Uses
      ECodes,
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      FileIO,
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

    Const
     { This defines the closest to zero for practical purposes }
      Too_Small = 0.0001;

     { This defines the default calculation used for the distance }
      Default_Distance_Calculation: Distance_Calculation_Type = Inverse;

     { The define the maximum sizes for the memory arrays }
      Max_Byte_Array_Size = Memory_Block_Limit;
      Max_Word_Array_Size = Max_Byte_Array_Size div 2;
      Max_DWord_Array_Size = Max_Word_Array_Size div 2;

     { This defines the forward vector }
      Forward_Vector: Vector_3D_Type = ( X:0.0; Y:0.0; Z:1.0; W:0.0 );
     { This defines the upward vector }
      Upward_Vector: Vector_3D_Type = ( X:0.0; Y:1.0; Z:0.0; W:0.0 );
     { This defines the leftward vector }
      Left_Vector: Vector_3D_Type = ( X:-1.0; Y:0.0; Z:0.0; W:0.0 );
     { This defines the rightward vector }
      Right_Vector: Vector_3D_Type = ( X:1.0; Y:0.0; Z:0.0; W:0.0 );

    Type
     { These types are used to access memory arrays - DO NOT CHANGE! }
      Memory_Array8 = packed Array[ 0 .. Max_Byte_Array_Size ] of Byte;
      Memory_Array16 = packed Array[ 0 .. Max_Word_Array_Size ] of Integer;
      Memory_Array32 = packed Array[ 0 .. Max_DWord_Array_Size  ] of LongInt;

      Char4 = packed Array[ 0 .. 3 ] of Char;

     { Defines types used in sample conversions - DO NOT CHANGE! }
      Sample8_Bucket_Type = packed Array[ 1 .. 10 ] of Byte;
      Sample16_Bucket_Type = packed Array[ 1 .. 10 ] of Integer;

     { Defines pointers to the memory arrays }
      Memory_Array8_Pointer = ^Memory_Array8;
      Memory_Array16_Pointer = ^Memory_Array16;
      Memory_Array32_Pointer = ^Memory_Array32;

     { Defines the resampler object type }
      Resampler_Type  = Object
                          Source_8Bit,
                          Destination_8Bit: Memory_Array8_Pointer;
                          Source_16Bit,
                          Destination_16Bit: Memory_Array16_Pointer;
                          Source_32Bit: Memory_Array32_Pointer;
                          Source_Size,
                          Destination_Size,
                          Source_Samples_Per_Second,
                          Destination_Samples_Per_Second: LongWord;
                          Source_Channels,
                          Destination_Channels,
                          Source_Bits_Per_Channel,
                          Destination_Bits_Per_Channel: Byte;
                          Blend: Boolean;
                          Constructor Start( Combine: Boolean );
                          Destructor  Finish;
                          Function    Resample: LongInt;
                          Function    Set_Up_Source( Var Source; Size, Samples_Per_Second: LongWord;
                                                     Channels, Bits_Per_Channel: Byte ): LongInt;
                          Function    Set_Up_Destination( Var Data: Resample_Record_Type ): LongInt;
                         private
                          Procedure Blend_Down8( Var Samples: Sample8_Bucket_Type );
                          Procedure Blend_Down16( Var Samples: Sample16_Bucket_Type );
                          Function  Resample8to8: LongInt;
                          Function  Resample16to8: LongInt;
                          Function  Resample32to8: LongInt;
                          Function  Resample8to16: LongInt;
                          Function  Resample16to16: LongInt;
                          Function  Resample32to16: LongInt;
                        End;

    Var
     { This holds the old exit routine }
      Exit_Routine: Pointer;

     {$IfDef Trace}
     { Defines a trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

     {$IfDef MixSemaphore}
     { This semaphore is necessary to prevent corruption }
      Global_Mix: Semaphore_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  To String.

    this function is used internally for
    converting real type value to
    strings for tracing.

***************************************)

    Function ToString( Number: My_Real_Type ): String;
      Var
        My_Result: String;
      Begin
        Str( Number: 10: 5, My_Result );
       { Set the return value }
        ToString := My_Result;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Calculate bytes per sample.

    As previously defined.

***************************************)

    Function Calculate_Bytes_Per_Sample( Bits_Per_Sample: Byte ): Byte;
      Const
        Title = 'Calculate_Bytes_Per_Sample';
      Var
        My_Result: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Case Bits_Per_Sample of
          0:
            My_Result := 0;
          1 .. 8:
            My_Result := 1;
          9 .. 16:
            My_Result := 2;
          17 .. 24:
            My_Result := 4; {3}
          25 .. 32:
            My_Result := 4;
          33 .. 64:
            My_Result := ( ( Bits_Per_Sample + 7 ) div 8 );
        End; {case}
       { Set the return value }
        Calculate_Bytes_Per_Sample := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Calculate buffer needed.

    This function calculates the size of
    a buffer needed to hold the given
    sample.

***************************************)

    Function Calculate_Buffer_Needed( Channels: Word; Bits_Per_Sample: Byte; Samples: LongWord; Ratio: Single ): LongWord;
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Const
        Title = 'Calculate_Buffer_Needed';
      Var
        Size_Needed: Double;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Size_Needed := Channels * Samples * Calculate_Bytes_Per_Sample( Bits_Per_Sample ) * Ratio;
       { Set the return value }
        Calculate_Buffer_Needed := Trunc( Size_Needed );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}
{$IfOpt R+}       (* Turn off Range checking for next routines *)
 {$UnDef Temp_R_1}
{$Else}
 {$Define Temp_R_1}
 {$R-}
{$EndIf}
{$IfOpt Q+}       (* Turn off Overflow checking for next routines *)
 {$UnDef Temp_Q_1}
{$Else}
 {$Define Temp_Q_1}
 {$Q-}
{$EndIf}
{----------------------------------------------------------------------------}

(***************************************

  Function:  No volume change.

    This function returns true if the
    volume is full over all channels,
    otherwise false.

***************************************)

    Function No_Volume_Change( Var Volume: Volume_Array_Type; Channels: LongWord ): Boolean;
      Var
        Indexer: LongWord;
      Begin
       (* No tracing for sake of speed *)
       { For each channel, check the volume level }
        For Indexer := 1 to Channels do
          If Volume[ Indexer ] <> 255
            then
              Begin
                No_Volume_Change := False;
               { No need to check any further, we can exit to save time }
                Exit;
              End;
       { Set the return value }
        No_Volume_Change := True;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Volume Copy 8.

    This Procedure copies the 8 bit data
    stream from source to destination
    but also can alter the stream's
    volume while doing it.

***************************************)

    Procedure VolumeCopy8( Var Source, Destination; Amount: LongWord;
                           Volume: Volume_Array_Type; Channels: LongWord; Faster: Boolean );
      Var
        Source_Memory: Memory_Array8 absolute Source;
        Destination_Memory: Memory_Array8 absolute Destination;
       {$IfDef Arm}
        Volume_Pointer: Pointer;
       {$EndIf}
        Temp: LongInt;
        Indexer1,
        Indexer2,
        My_Index: LongWord;
      Begin
       (* No tracing for sake of speed *)
        If Amount = 0
          then
            Exit;
       { if there is no volume changes, we can do a simple and fast copy }
        If Faster
          then
            Begin
             {$IfDef AMD64}
              Asm
                MovSXD RCx, Amount
                Mov RSi, Source
                Mov RDi, Destination
                ClD
                ShR RCx, 1
                JNC @Over1
                MovSB
                @Over1:
                ShR RCx, 1
                JNC @Over2
                MovSW
                @Over2:
                ShR RCx, 1
                JNC @Over3
                MovSD
                @Over3:
                JRCxZ @Done
                Rep
                  MovSQ
                @Done:
              End [ 'RCx', 'RSi', 'RDi' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                Mov ECx, Amount
                Mov ESi, Source
                Mov EDi, Destination
                JECxZ !Done
                ClD
                Rep
                  MovSB
                !Done:
              End;
             {$Else}
              Asm
                Push ECx
                Push EDi
                Push ESi
                Mov ECx, Amount
                Mov ESi, Source
                Mov EDi, Destination
                JECxZ @Done
                ClD
                Rep
                  MovSB
                @Done:
                Pop ESi
                Pop EDi
                Pop ECx
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Asm
                LdR R0, Amount
                LdR R1, Source
                LdR R2, Destination
                Cmp R0, #0
                BLE .LDone
                .Loop:
                LdRB R3, [ R1 ], #1
                StRB R3, [ R2 ], #1
                SubS R0, R0, #1
                BGt .Loop
                .LDone:
              End [ 'R0', 'R1', 'R2', 'R3' ];
             {$Else}
             {$IfDef Arm64}
{$IfDef Old}
              Asm
                LdR W0, Amount
                LdR X1, Source
                LdR X2, Destination
                Cmp W0, WZR
                B.LE .LDone
                TBZ W0, #0, .LOver1
                LdRB W3, [ X1 ], #1
                StRB W3, [ X2 ], #1
                Sub W0, W0, #1
                .LOver1:
                TBZ W0, #1, .LOver2
                LdRH W3, [ X1 ], #2
                StRH W3, [ X2 ], #2
                Sub W0, W0, #2
                .LOver2:
                TBZ W0, #2, .LOver3
                LdR W3, [ X1 ], #4
                StR W3, [ X2 ], #4
                Sub W0, W0, #4
                .LOver3:
                CBZ W0, .LDone
                .Loop:
                LdR X3, [ X1 ], #8
                StR X3, [ X2 ], #8
                SubS W0, W0, #8
                B.Gt .Loop
                .LDone:
              End [ 'W0', 'X1', 'X2', 'X3' ];
{$Else}
              Asm
                LdR W0, Amount
                LdR X1, Source
                LdR X2, Destination
                Cmp W0, WZR
                B.LE .LDone
                TBZ W0, #0, .LOver1
                LdRB W3, [ X1 ], #1
                Sub W0, W0, #1
                StRB W3, [ X2 ], #1
                .LOver1:
                TBZ W0, #1, .LOver2
                LdRH W3, [ X1 ], #2
                Sub W0, W0, #2
                StRH W3, [ X2 ], #2
                .LOver2:
                TBZ W0, #2, .LOver3
                LdR W3, [ X1 ], #4
                Sub W0, W0, #4
                StR W3, [ X2 ], #4
                .LOver3:
                TBZ W0, #3, .LOver4
                LdR X3, [ X1 ], #8
                Sub W0, W0, #8
                StR X3, [ X2 ], #8
                .LOver4:
                CBZ W0, .LDone
                .Loop:
                LdP X3, X4, [ X1 ], #16
                SubS W0, W0, #16
                StP X3, X4, [ X2 ], #16
                B.Gt .Loop
                .LDone:
              End [ 'W0', 'X1', 'X2', 'X3', 'X4' ];
{$EndIf}
             {$Else}
              Move( Source, Destination, Amount )
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
            End
          else
            Begin
             { Otherwise we have to adjust the volume of the samples }
              My_Index := 0;
             {$IfDef Optimize}
              Indexer2 := 1;
             {$IfDef AMD64}
              Asm
                Mov RSi, Source
                Mov RDi, Destination
                Prefetch [ RSi ]
                PrefetchW [ RDi ]
                MovSXD RCx, Amount
                MovSXD RBx, Indexer2
                JRCxZ @Done
               { Repeat }
                ClD
                Mov R8d, Channels
                @Repeat1:
               { Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 }
                LodSB
                Mul byte ptr Volume[ RBx - 1 ]
               { Inc( Indexer2 ) }
                Inc EBx
               { Destination_Memory[ My_Index ] := Byte( Temp ); Inc( My_Index ) }
                Mov [ RDi ], Ah (* store result div 256 *)
               { If Indexer2 > Channels then Indexer2 := 1 }
                Cmp EBx, R8d
                JLE @Over1
                Mov EBx, 1
                @Over1:
                Inc RDi
               { Until ( My_Index >= Amount ) }
                Loop @Repeat1
                @Done:
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                Mov EBx, Indexer2
                Mov ECx, Amount
                Mov ESi, Source
                Mov EDi, Destination
                JECxZ !Done
                ClD
                !Repeat1:
                LodSB
                Mul byte ptr Volume[ EBx - 1 ]
                Mov Al, Ah
                Inc EBx
                StoSB
                Cmp EBx, Channels
                JLE !Over1
                Mov EBx, 1
                !Over1:
                Loop !Repeat1
                !Done:
              End;
             {$Else}
              Asm
                PushAD
                Mov EBx, Indexer2
                Mov ECx, Amount
                Mov ESi, Source
                Mov EDi, Destination
                JECxZ @Done
               { Repeat }
                ClD
                @Repeat1:
               { Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 }
                LodSB
                Mul byte ptr Volume[ EBx - 1 ]
                Mov Al, Ah  (* Div 256 *)
               { Inc( Indexer2 ) }
                Inc EBx
               { Destination_Memory[ My_Index ] := Byte( Temp ); Inc( My_Index ) }
                StoSB
               { If Indexer2 > Channels then Indexer2 := 1 }
                Cmp EBx, Channels
                JLE @Over1
                Mov EBx, 1
                @Over1:
               { Until ( My_Index >= Amount ) }
                Loop @Repeat1
                @Done:
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Volume_Pointer := @Volume;
              Asm
                LdR R1, Destination
                LdR R2, My_Index
                LdR R3, Indexer2
                LdR R4, Amount
                LdR R5, Channels
                LdR R6, Volume_Pointer
                LdR R7, Source
                Sub R6, R6, #1
               (* Repeat *)
                .Loop:
               (* Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256  *)
                LdRB R0, [ R7, R2 ]
                LdRB R8, [ R6, R3 ]
                Mul R0, R0, R8
                ASR R0, R0, #8
               (* Destination_Memory[ My_Index ] := Byte( Temp ) *)
                StRB R0, [ R1, R2 ]
               (* Inc( Indexer2 ) *)
                Add R3, R3, #1
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp R3, R5
                MovHi R3, #1
               (* Inc( My_Index ) *)
                Add R2, R2, #1
               (* Until ( My_Index >= Amount ) *)
                Cmp R2, R4
                BLt .Loop
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
             {$Else}
             {$IfDef Arm64}
              Volume_Pointer := @Volume;
              Asm
                LdR X1, Destination
                LdR W2, My_Index
                LdR W3, Indexer2
                LdR W4, Amount
                LdR W5, Channels
                LdR X6, Volume_Pointer
                LdR X7, Source
                Sub X6, X6, #1
               (* Repeat *)
                .Loop:
               (* Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256  *)
                LdRB W0, [ X7, X2 ]
                LdRB W8, [ X6, X3 ]
                Mul W0, W0, W8
                ASR W0, W0, #8
               (* Inc( Indexer2 ) *)
                Add X3, X3, #1
               (* Destination_Memory[ My_Index ] := Byte( Temp ) *)
                StRB W0, [ X1, X2 ]
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp W3, W5
                B.LS .LOver
                Mov X3, #1
                .LOver:
               (* Inc( My_Index ) *)
                Add X2, X2, #1
               (* Until ( My_Index >= Amount ) *)
                Cmp X2, X4
                B.Lt .Loop
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8' ];
             {$Else}
              Repeat
                Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8;
                Destination_Memory[ My_Index ] := Byte( Temp );
                Inc( Indexer2 );
                If Indexer2 > Channels
                  then
                    Indexer2 := 1;
                Inc( My_Index );
              Until ( My_Index >= Amount );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              For Indexer1 := 0 to Pred( Amount div Channels ) do
                For Indexer2 := 1 to Channels do
                  Begin
                    Temp := Source_Memory[ My_Index ];
                    Temp := ( Temp * Volume[ Indexer2 ] ) div 256;
                    Destination_Memory[ My_Index ] := Byte( Temp );
                    Inc( My_Index );
                  End;
             {$EndIf} {Optimize}
            End;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Volume Copy 16.

    This procedure copies the 16 bit
    data stream from source to
    destination but also can alter the
    stream's volume while doing it.

***************************************)

    Procedure VolumeCopy16( Var Source, Destination; Amount: LongWord;
                            Volume: Volume_Array_Type; Channels: LongWord; Faster: Boolean );
      Var
        Source_Memory: Memory_Array16 absolute Source;
        Destination_Memory: Memory_Array16 absolute Destination;
       {$IfDef Arm}
        Volume_Pointer: Pointer;
       {$EndIf}
        Temp: LongInt;
        Indexer1,
        Indexer2,
        My_Index: LongWord;
      Begin
       (* No tracing for sake of speed *)
        If Amount = 0
          then
            Exit;
       { if there is no volume changes, we can do a simple and fast copy }
        If Faster
          then
            Begin
             {$IfDef AMD64}
              Asm
                MovSXD RCx, Amount
                Mov RSi, Source
                Mov RDi, Destination
                SAR RCx, 1
                JRCxZ @Done
                ClD
                ShR RCx, 1
                JNC @Over1
                MovSW
                @Over1:
                ShR RCx, 1
                JNC @Over2
                MovSD
                @Over2:
                JRCxZ @Done
                Rep
                  MovSQ
                @Done:
              End [ 'RCx', 'RSi', 'RDi' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                Mov ECx, Amount
                Mov ESi, Source
                Mov EDi, Destination
                SAR ECx, 1
                JECxZ !Done
                ClD
                Rep
                  MovSW
                !Done:
              End;
             {$Else}
              Asm
                Push ECx
                Push EDi
                Push ESi
                Mov ECx, Amount
                Mov ESi, Source
                Mov EDi, Destination
                SAR ECx, 1
                JECxZ @Done
                ClD
                Rep
                  MovSW
                @Done:
                Pop ESi
                Pop EDi
                Pop ECx
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Asm
                LdR R0, Amount
                LdR R1, Source
                ASR R0, R0, #1
                LdR R2, Destination
                Cmp R0, #0
                BLE .LDone
                .Loop:
                LdRH R3, [ R1 ], #2
                StRH R3, [ R2 ], #2
                SubS R0, R0, #1
                BGt .Loop
                .LDone:
              End [ 'R0', 'R1', 'R2', 'R3' ];
             {$Else}
             {$IfDef Arm64}
{$IfDef Old}
              Asm
                LdR W0, Amount
                LdR X1, Source
                ASR W0, W0, #1
                LdR X2, Destination
                Cmp W0, WZR
                B.LE .LDone
                TBZ W0, #0, .LOver1
                LdRH W3, [ X1 ], #2
                StRH W3, [ X2 ], #2
                Sub W0, W0, #1
                .LOver1:
                TBZ W0, #1, .LOver2
                LdR W3, [ X1 ], #4
                StR W3, [ X2 ], #4
                Sub W0, W0, #2
                .LOver2:
                CBZ W0, .LDone
                .Loop:
                LdR X3, [ X1 ], #8
                StR X3, [ X2 ], #8
                SubS W0, W0, #4
                B.Gt .Loop
                .LDone:
              End [ 'X0', 'X1', 'X2', 'X3' ];
{$Else}
              Asm
                LdR W0, Amount
                LdR X1, Source
                ASR W0, W0, #1
                LdR X2, Destination
                Cmp W0, WZR
                B.LE .LDone
                TBZ W0, #0, .LOver1
                LdRH W3, [ X1 ], #2
                Sub W0, W0, #1
                StRH W3, [ X2 ], #2
                .LOver1:
                TBZ W0, #1, .LOver2
                LdR W3, [ X1 ], #4
                Sub W0, W0, #2
                StR W3, [ X2 ], #4
                .LOver2:
                TBZ W0, #1, .LOver3
                LdR X3, [ X1 ], #8
                Sub W0, W0, #4
                StR X3, [ X2 ], #8
                .LOver3:
                CBZ W0, .LDone
                .Loop:
                LdP X3, X4, [ X1 ], #16
                SubS W0, W0, #8
                StP X3, X4, [ X2 ], #16
                B.Gt .Loop
                .LDone:
              End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
{$EndIf}
             {$Else}
              Move( Source, Destination, Amount )
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
            End
          else
            Begin
             { Otherwise we have to adjust the volume of the samples }
              My_Index := 0;
             {$IfDef Optimize}
              Indexer2 := 1;
              Indexer1 := ( Amount div 2 );
             {$IfDef AMD64}
              Asm
                Mov RSi, Source
                Mov RDi, Destination
                Prefetch [ RSi ]
                PrefetchW [ RDi ]
                Mov ECx, My_Index
                MovSXD RBx, Indexer2
                ClD
                Mov R8d, Channels
               { Repeat }
                @Repeat1:
               { Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 }
                MovZX EAx, byte ptr Volume[ RBx - 1 ]
                MovSX EDx, word ptr [ RSi ]
               { Inc( Indexer2 ) }
                Inc RBx
                LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                IMul EDx
               { If Indexer2 > Channels then Indexer2 := 1 }
                Cmp EBx, R8d
                JLE @Over1
                Mov EBx, 1
                @Over1:
                SAR EAx, 8
               { Inc( My_Index ) }
                Inc ECx
               { Destination_Memory[ My_Index ] := Integer( Temp ) }
                StoSW
               { Until ( My_Index >= Indexer1 ) }
                Cmp ECx, Indexer1
                JL @Repeat1
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                Mov EBx, Indexer2
                Mov ECx, My_Index
                Mov ESi, Source
                Mov EDi, Destination
                ClD
                !Repeat1:
                MovZX EAx, byte ptr Volume[ EBx - 1 ]
                MovSX EDx, word ptr [ ESi ]
                Add ESi, 2
                IMul EDx
                SAR EAx, 8
                StoSW
                Inc EBx
                Cmp EBx, Channels
                JLE !Over1
                Mov EBx, 1
                !Over1:
                Inc ECx
                Cmp ECx, Indexer1
                JL !Repeat1
              End;
             {$Else}
              Asm
                PushAD
                Mov EBx, Indexer2
                Mov ECx, My_Index
                Mov ESi, Source
                Mov EDi, Destination
               { Repeat }
                ClD
                @Repeat1:
               { Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 }
                MovZX EAx, byte ptr Volume[ EBx - 1 ]
                MovSX EDx, word ptr [ ESi ]
                Add ESi, 2
                IMul EDx
                SAR EAx, 8
               { Destination_Memory[ My_Index ] := Integer( Temp ) }
                StoSW
               { Inc( Indexer2 ) }
                Inc EBx
               { If Indexer2 > Channels then Indexer2 := 1 }
                Cmp EBx, Channels
                JLE @Over1
                Mov EBx, 1
                @Over1:
               { Inc( My_Index ) }
                Inc ECx
               { Until ( My_Index >= Indexer1 ) }
                Cmp ECx, Indexer1
                JL @Repeat1
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Volume_Pointer := @Volume;
              Asm
                LdR R1, Destination
                LdR R2, My_Index
                LdR R3, Indexer2
                LdR R4, Indexer1
                LdR R5, Channels
                LdR R6, Volume_Pointer
                LdR R7, Source
                Sub R6, R6, #1
               (* Repeat *)
                .Loop:
               (* Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 *)
                LSL R9, R2, #1
                LdRSH R0, [ R7, R9 ]
                LdRB R8,  [ R6, R3 ]
                Mul R0, R0, R8
                LSR R0, R0, #8
               (* Destination_Memory[ My_Index ] := Integer( Temp ) *)
                StRH R0, [ R1, R9 ]
               (* Inc( Indexer2 ) *)
                Add R3, R3, #1
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp R3, R5
                MovHi R3, #1
               (* Inc( My_Index ) *)
                Add R2, R2, #1
               (* Until ( My_Index >= Indexer1 ) *)
                Cmp R2, R4
                BLt .Loop
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9' ];
             {$Else}
             {$IfDef Arm64}
              Volume_Pointer := @Volume;
              Asm
                LdR X1, Destination
                LdR W2, My_Index
                LdR W3, Indexer2
                LdR W4, Indexer1
                LdR W5, Channels
                LdR X6, Volume_Pointer
                LdR X7, Source
                Sub X6, X6, #1
               (* Repeat *)
                .Loop:
               (* Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 *)
                LSL X9, X2, #1
                LdRB W8, [ X6, X3 ]
                LdRSH W0, [ X7, X9 ]
                Mul W0, W0, W8
               (* Inc( Indexer2 ) *)
                Add W3, W3, #1
                LSR W0, W0, #8
               (* Destination_Memory[ My_Index ] := Integer( Temp ) *)
                StRH W0, [ X1, X9 ]
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp W3, W5
                B.LE .LOver
                Mov W3, #1
                .LOver:
               (* Inc( My_Index ) *)
                Add X2, X2, #1
               (* Until ( My_Index >= Indexer1 ) *)
                Cmp X2, X4
                B.Lt .Loop
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7', 'X8', 'X9' ];
             {$Else}
              Repeat
                Temp := ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8;
                Destination_Memory[ My_Index ] := Integer( Temp );
                Inc( Indexer2 );
                If Indexer2 > Channels
                  then
                    Indexer2 := 1;
                Inc( My_Index );
              Until ( My_Index >= Indexer1 );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              For Indexer1 := 0 to Pred( ( Amount div 2 ) div Channels ) do
                For Indexer2 := 1 to Channels do
                  Begin
                    Temp := Source_Memory[ My_Index ];
                    Temp := ( Temp * Volume[ Indexer2 ] ) div 256;
                    Destination_Memory[ My_Index ] := Integer( Temp );
                    Inc( My_Index );
                  End;
             {$EndIf} {Optimize}
            End;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Volume mix 8.

    This procedure mixes the 8 bit data
    streams together but also can alter
    the source stream's volume while
    doing so.

***************************************)

    Procedure VolumeMix8( Var Source, Destination; Amount: LongWord;
                          Volume: Volume_Array_Type; Channels: LongWord; Faster: Boolean );
      Var
        Source_Memory: Memory_Array8 absolute Source;
        Destination_Memory: Memory_Array8 absolute Destination;
       {$IfDef Arm}
        Volume_Pointer: Pointer;
       {$EndIf}
        Temp: LongInt;
        Indexer1,
        Indexer2,
        My_Index: LongWord;
      Begin
       (* No tracing for sake of speed *)
        If Amount = 0
          then
            Exit;
       { if there is no volume changes, we can do a simpler and faster copy }
        If Faster
          then
            Begin
              My_Index := 0;
             {$IfDef Optimize}
             {$IfDef AMD64}
              Asm
                Mov RSi, Source
                Mov RDi, Destination
                Prefetch [ RSi ]
                PrefetchW [ RDi ]
                MovSXD RCx, Amount
                Mov R8w, 255
               { Repeat }
                ClD
                @Repeat1:
               { Check to see if we have a 16 byte chunk }
                Cmp RCx, 16
                JL @Single
               { Do the addition 16 bytes at a time }
                LdDQU Xmm0, [ RSi ]
                LdDQU Xmm1, [ RDi ]
                LEA RSi, [ RSi + 16 ]  { Add RSi, 16 }
                PAddUSB Xmm0, Xmm1
                LEA RCx, [ RCx - 16 ]  { Sub RCx, 16 }
                MovDQU [ RDi ], Xmm0
                LEA RDi, [ RDi + 16 ]  { Add RDi, 16 }
                JRCxZ @Done
                Jmp @Repeat1
                @Single:
               { Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] }
                LodSB
                Add Al, [ RDi ]
               { If Temp > 255 then Temp := 255 }
                CMovC RAx, R8
               { Destination_Memory[ My_Index ] := Byte( Temp ) }
               { Inc( My_Index ) }
                StoSB
               { Until ( My_Index >= Amount ) }
                Loop @Repeat1
                @Done:
              End [ 'RAx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'Xmm0', 'Xmm1' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                Mov ESi, Source
                Mov EDi, Destination
                Mov ECx, Amount
                ClD
                !Repeat1:
                LodSB
                Add Al, [ EDi ]
                JNC !Over1
                Mov Al, 255
                !Over1:
                StoSB
                Loop !Repeat1
              End;
             {$Else}
              Asm
                PushAD
                Mov ESi, Source
                Mov EDi, Destination
                Mov ECx, Amount
               { Repeat }
                ClD
                @Repeat1:
               { Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] }
                LodSB
                Add Al, [ EDi ]
               { If Temp > 255 then Temp := 255 }
                JNC @Over1
                Mov Al, 255
                @Over1:
               { Destination_Memory[ My_Index ] := Byte( Temp ); Inc( My_Index ) }
                StoSB
               { Until ( My_Index >= Amount ) }
                Loop @Repeat1
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Asm
                LdR R0, Source
                LdR R1, Destination
                LdR R2, My_Index
                LdR R3, Amount
               (* Repeat *)
                .Loop:
               (* Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] *)
                LdRB R4, [ R0, R2 ]
                LdRB R5, [ R1, R2 ]
                Add R4, R4, R5
               (* If Temp > 255 then Temp := 255 *)
                Cmp R4, #255
                MovHi R4, #255
               (* Destination_Memory[ My_Index ] := Byte( Temp ) *)
                StRB R4, [ R1, R2 ]
               (* Inc( My_Index ) *)
                Add R2, R2, #1
               (* Until ( My_Index >= Amount ) *)
                Cmp R2, R3
                BLt .Loop
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5' ];
             {$Else}
             {$IfDef Arm64}
              Asm
                LdR X0, Source
                LdR X1, Destination
                LdR W2, My_Index
                LdR W3, Amount
                Mov W6, #255
               (* Repeat *)
                .Loop:
               (* Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] *)
                LdRB W4, [ X0, X2 ]
                LdRB W5, [ X1, X2 ]
                Add W4, W4, W5
               (* If Temp > 255 then Temp := 255 *)
                Cmp W4, W6
                CSel W4, W4, W6, Lt
               (* Destination_Memory[ My_Index ] := Byte( Temp ) *)
                StRB W4, [ X1, X2 ]
               (* Inc( My_Index ) *)
                Add X2, X2, #1
               (* Until ( My_Index >= Amount ) *)
                Cmp W2, W3
                B.Lt .Loop
              End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'W6' ];
             {$Else}
              Repeat
                Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ];
                If Temp > 255
                  then
                    Temp := 255;
                Destination_Memory[ My_Index ] := Byte( Temp );
                Inc( My_Index );
              Until ( My_Index >= Amount )
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              For Indexer1 := 0 to Pred( Amount ) do
                Begin
                  Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ];
                  If Temp > 255
                    then
                      Temp := 255;
                  Destination_Memory[ My_Index ] := Byte( Temp );
                  Inc( My_Index );
                End;
             {$EndIf} {Optimize}
            End
          else
            Begin
             { Otherwise we have to adjust the volume of the samples }
              My_Index := 0;
             {$IfDef Optimize}
              Indexer2 := 1;
             {$IfDef AMD64}
              Asm
                Mov RSi, Source
                Mov RDi, Destination
                Prefetch [ RSi ]
                PrefetchW [ RDi ]
                MovSXD RBx, Indexer2
                MovSXD RCx, Amount
                Mov R8w, 255
                Mov R9d, Channels
               { Repeat }
                ClD
                @Repeat1:
               { Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 ) + Destination_Memory[ My_Index ] }
                LodSB
                Mul byte ptr Volume[ RBx - 1 ]
               { Inc( Indexer2 ) }
                Inc EBx
                Mov Al, Ah  (* Div 256 *)
                Add Al, [ RDi ]
               { If Temp > 255 then Temp := 255 }
                CMovC RAx, R8
               {  Destination_Memory[ My_Index ] := Byte( Temp ); Inc( My_Index ) }
               { If Indexer2 > Channels then }
                Cmp EBx, R9d
                JLE @Over2
               { Indexer2 := 1 }
                Mov EBx, 1
                @Over2:
                StoSB
                { Until ( My_Index >= Amount ); }
                Loop @Repeat1
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                Mov ESi, Source
                Mov EDi, Destination
                Mov EBx, Indexer2
                Mov ECx, Amount
                ClD
                !Repeat1:
                LodSB
                Mul byte ptr Volume[ EBx - 1 ]
                Mov Al, Ah
                Add Al, [ EDi ]
                JNC !Over1
                Mov Al, 255
                !Over1:
                StoSB
                Inc EBx
                Cmp EBx, Channels
                JLE !Over2
                Mov EBx, 1
                !Over2:
                Loop !Repeat1
              End;
             {$Else}
              Asm
                PushAD
                Mov ESi, Source
                Mov EDi, Destination
                Mov EBx, Indexer2
                Mov ECx, Amount
               { Repeat }
                ClD
                @Repeat1:
               { Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 ) + Destination_Memory[ My_Index ] }
                LodSB
                Mul byte ptr Volume[ EBx - 1 ]
                Mov Al, Ah  (* Div 256 *)
                Add Al, [ EDi ]
               { If Temp > 255 then Temp := 255 }
                JNC @Over1
                Mov Al, 255
                @Over1:
               {  Destination_Memory[ My_Index ] := Byte( Temp ); Inc( My_Index ) }
                StoSB
               { Inc( Indexer2 ) }
                Inc EBx
               { If Indexer2 > Channels then Indexer2 := 1 }
                Cmp EBx, Channels
                JLE @Over2
                Mov EBx, 1
                @Over2:
                { Until ( My_Index >= Amount ) }
                Loop @Repeat1
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Volume_Pointer := @Volume;
              Asm
                LdR R1, Destination
                LdR R2, My_Index
                LdR R3, Indexer2
                LdR R4, Amount
                LdR R5, Channels
                LdR R6, Volume_Pointer
                LdR R7, Source
                Sub R6, R6, #1
               (* Repeat *)
                .Loop:
               (* Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8 ) + Destination_Memory[ My_Index ] *)
                LdRB R0, [ R7, R2 ]
                LdRB R8, [ R6, R3 ]
                Mul R0, R0, R8
                LdRB R8, [ R1, R2 ]
                Add R0, R8, R0, LSR #8
               (* If Temp > 255 then Temp := 255 *)
                Cmp R0, #255
                MovHi R0, #255
               (* Destination_Memory[ My_Index ] := Byte( Temp ) *)
                StRB R0, [ R1, R2 ]
               (* Inc( Indexer2 ) *)
                Add R3, R3, #1
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp R3, R5
                MovHi R3, #1
               (* Inc( My_Index ) *)
                Add R2, R2, #1
               (* Until ( My_Index >= Amount ) *)
                Cmp R2, R4
                BLt .Loop
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
             {$Else}
             {$IfDef Arm64}
              Volume_Pointer := @Volume;
              Asm
                LdR X1, Destination
                LdR W2, My_Index
                LdR W3, Indexer2
                LdR W4, Amount
                LdR W5, Channels
                LdR X6, Volume_Pointer
                LdR X7, Source
                Sub X6, X6, #1
                Mov W9, #255
               (* Repeat *)
                .Loop:
               (* Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8 ) + Destination_Memory[ My_Index ] *)
                LdRB W0, [ X7, X2 ]
                LdRB W10, [ X6, X3 ]
                LdRB W8, [ X1, X2 ]
                Mul W0, W0, W10
               {$IfDef HasBug}
                .Long 0x0B402100  (* Add W0,W8,W0,LSR #8 *)
               {$Else}
                Add W0, W8, W0, LSR #8
               {$EndIf}
               (* If Temp > 255 then Temp := 255 *)
                Cmp W0, W9
                CSel W0, W0, W9, Lt
               (* Inc( Indexer2 ) *)
                Add W3, W3, #1
               (* Destination_Memory[ My_Index ] := Byte( Temp ) *)
                StRB W0, [ X1, X2 ]
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp W3, W5
                B.Ls .LOver2
                Mov W3, #1
                .LOver2:
               (* Inc( My_Index ) *)
                Add X2, X2, #1
               (* Until ( My_Index >= Amount ) *)
                Cmp X2, X4
                B.Lt .Loop
              End [ 'W0', 'X1', 'X2', 'X3', 'X4', 'W5', 'X6', 'X7', 'W8', 'W9', 'W10' ];
             {$Else}
              Repeat
                Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8 ) + Destination_Memory[ My_Index ];
                If Temp > 255
                  then
                    Temp := 255;
                Destination_Memory[ My_Index ] := Byte( Temp );
                Inc( Indexer2 );
                If Indexer2 > Channels
                  then
                    Indexer2 := 1;
                Inc( My_Index );
              Until ( My_Index >= Amount );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              For Indexer1 := 0 to Pred( Amount div Channels ) do
                For Indexer2 := 1 to Channels do
                  Begin
                    Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 ) + Destination_Memory[ My_Index ];
                    If Temp > 255
                      then
                        Temp := 255;
                    Destination_Memory[ My_Index ] := Byte( Temp );
                    Inc( My_Index );
                  End;
             {$EndIf} {Optimize}
            End;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Volume mix 16.

    This procedure mixes the 16 bit data
    streams together but also can alter
    the source stream's volume while
    doing so.

***************************************)

    Procedure VolumeMix16( Var Source, Destination; Amount: LongWord;
                           Volume: Volume_Array_Type; Channels: LongWord; Faster: Boolean );
      Var
        Source_Memory: Memory_Array16 absolute Source;
        Destination_Memory: Memory_Array16 absolute Destination;
       {$IfDef Arm}
        Volume_Pointer: Pointer;
        Low_Value,
        High_Value: LongInt;
       {$EndIf}
        Temp: LongInt;
        Indexer1,
        Indexer2,
        My_Index: LongWord;
      Begin
       (* No tracing for sake of speed *)
        If Amount = 0
          then
            Exit;
       {$IfDef Arm}
        Low_Value := -32768;
        High_Value := 32767;
       {$EndIf}
       { if there is no volume changes, we can do a simpler and faster copy }
        If Faster
          then
            Begin
              My_Index := 0;
             {$IfDef Optimize}
              Indexer1 := ( Amount div 2 );
             {$IfDef AMD64}
              Asm
                Mov RSi, Source
                Mov RDi, Destination
                Prefetch [ RSi ]
                PrefetchW [ RDi ]
                Mov R8d, 32767
                Mov R9d, -32768
                MovSXD RCx, Indexer1
                ClD
               { Repeat }
                @Repeat1:
               { Check to see if we have a 8 word chunk }
                Cmp RCx, 8
                JL @Single
               { Do the addition 8 words at a time }
                LdDQU Xmm0, [ RSi ]
                LdDQU Xmm1, [ RDi ]
                LEA RSi, [ RSi + 16 ]  { Add RSi, 16 }
                PAddSW Xmm0, Xmm1
                LEA RCx, [ RCx - 8 ]   { Sub RCx, 8 }
                MovDQU [ RDi ], Xmm0
                LEA RDi, [ RDi + 16 ]  { Add RDi, 16 }
                JRCxZ @Done
                Jmp @Repeat1
                @Single:
               { Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] }
                MovSX EAx, word ptr [ RSi ]
                MovSX EBx, word ptr [ RDi ]
                LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                Add EAx, EBx
               { If Temp > 32767 then Temp := 32767 }
                Cmp EAx, R8d
                CMovG RAx, R8
                JGE @Over1
               { If Temp < -32768 then Temp := -32768 }
                Cmp EAx, R9d
                CMovL RAx, R9
               { Destination_Memory[ My_Index ] := Integer( Temp ) }
                @Over1:
               { Inc( My_Index ) }
                StoSW
               { Until ( My_Index >= Indexer1 ) }
                Loop @Repeat1
                @Done:
              End [ 'RAx', 'RBx', 'RCx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'Xmm0', 'Xmm1' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov ESi, Source
                Mov EDi, Destination
                Mov ECx, My_Index
                Mov EDx, 32767
                !Repeat1:
                MovSX EAx, word ptr [ ESi ]
                MovSX EBx, word ptr [ EDi ]
                Add ESi, 2
                Add EAx, EBx
                Cmp EAx, EDx
                JL !Over1
                Mov EAx, EDx
                Jmp !Over2
                !Over1:
                Cmp EAx, -32768
                JG !Over2
                Mov EAx, -32768
                !Over2:
                StoSW
                Inc ECx
                Cmp ECx, Indexer1
                JL !Repeat1
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov ESi, Source
                Mov EDi, Destination
                Mov ECx, My_Index
                Mov EDx, 32767
               { Repeat }
                @Repeat1:
               { Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] }
                MovSX EAx, word ptr [ ESi ]
                MovSX EBx, word ptr [ EDi ]
                Add ESi, 2
                Add EAx, EBx
               { If Temp > 32767 then Temp := 32767 }
                Cmp EAx, EDx
                JL @Over1
                Mov EAx, EDx
                Jmp @Over2
               { else }
                @Over1:
               { If Temp < -32768 then Temp := -32768 }
                Cmp EAx, -32768
                JG @Over2
                Mov EAx, -32768
                @Over2:
               { Destination_Memory[ My_Index ] := Integer( Temp ) }
                StoSW
               { Inc( My_Index ) }
                Inc ECx
               { Until ( My_Index >= Indexer1 ) }
                Cmp ECx, Indexer1
                JL @Repeat1
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Asm
                LdR R1, Destination
                LdR R2, My_Index
                LdR R5, Indexer1
                LdR R6, Source
                LdR R7, High_Value
                LdR R8, Low_Value
               (* Repeat *)
                .Loop1:
               (* Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] *)
                LSL R0, R2, #1
                LdRSH R3, [ R6, R0 ]
                LdRSH R4, [ R1, R0 ]
                Add R3, R3, R4
               (* If Temp > 32767 then Temp := 32767 *)
                Cmp R3, R7
                MovGt R3, R7
                BGE .LSkip
               (* If Temp < -32768 then Temp := -32768 *)
                Cmp R3, R8
                MovLt R3, R8
                .LSkip:
               (* Destination_Memory[ My_Index ] := Integer( Temp ) *)
                StRH R3, [ R1, R0 ]
               (* Inc( My_Index ) *)
                Add R2, R2, #1
               (* Until ( My_Index >= Indexer1 ) *)
                Cmp R2, R5
                BLt .Loop1
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
             {$Else}
             {$IfDef Arm64}
              Asm
                LdR X1, Destination
                LdR W2, My_Index
                LdR W5, Indexer1
                LdR X6, Source
                LdR W7, High_Value
                LdR W8, Low_Value
               (* Repeat *)
                .Loop1:
               (* Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ] *)
                LSL X0, X2, #1
                LdRSH W3, [ X6, X0 ]
                LdRSH W4, [ X1, X0 ]
                Add W3, W3, W4
               (* If Temp > 32767 then Temp := 32767 *)
                Cmp W3, W7
                CSel W3, W3, W7, LE
               (* If Temp < -32768 then Temp := -32768 *)
                Cmp W3, W8
                CSel W3, W3, W8, GE
               (* Destination_Memory[ My_Index ] := Integer( Temp ) *)
                StRH W3, [ X1, X0 ]
               (* Inc( My_Index ) *)
                Add X2, X2, #1
               (* Until ( My_Index >= Indexer1 ) *)
                Cmp W2, W5
                B.Lt .Loop1
              End [ 'X0', 'X1', 'W2', 'W3', 'W4', 'X5', 'X6', 'W7', 'W8' ];
             {$Else}
              Repeat
                Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ];
                If Temp > 32767
                  then
                    Temp := 32767
                  else
                    If Temp < -32768
                      then
                        Temp := -32768;
                Destination_Memory[ My_Index ] := Integer( Temp );
                Inc( My_Index );
              Until ( My_Index >= Indexer1 );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              For Indexer1 := 0 to Pred( Amount div 2 ) do
                Begin
                  Temp := Source_Memory[ My_Index ] + Destination_Memory[ My_Index ];
                  If Temp > 32767
                    then
                      Temp := 32767
                    else
                      If Temp < -32768
                        then
                          Temp := -32768;
                  Destination_Memory[ My_Index ] := Integer( Temp );
                  Inc( My_Index );
                End;
             {$EndIf} {Optimize}
            End
          else
            Begin
             { Otherwise we have to adjust the volume of the samples }
              My_Index := 0;
             {$IfDef Optimize}
              Indexer1 := Amount div 2;
              Indexer2 := 1;
             {$IfDef AMD64}
              Asm
                Mov RSi, Source
                Mov RDi, Destination
                Prefetch [ RSi ]
                Prefetch [ RDi ]
                Mov R8d, 32767
                Mov R9d, -32768
               { Repeat }
                ClD
                MovSXD R10, Indexer2
                Mov R11d, Channels
                Mov R12d, My_Index
                @Repeat1:
               { Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 ) + Destination_Memory[ My_Index ] }
                MovSX EAx, word ptr [ RSi ]
                MovZX EDx, byte ptr Volume[ R10 - 1 ]
                MovSX ECx, word ptr [ RDi ]
               { Inc( Indexer2 ) }
                Inc R10
                IMul EDx
                LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                SAR EAx, 8  (* IDiv 256 *)
               { Inc( My_Index ) }
                Inc R12d
                Add EAx, ECx
               { If Indexer2 > Channels then }
                Cmp R10d, R11d
                JLE @Over
               { Indexer2 := 1 }
                Mov R10d, 1
                @Over:
               { If Temp > 32767 then Temp := 32767 else }
                Cmp EAx, R8d
                CMovG RAx, R8
                JGE @Over1
               { If Temp < -32768 then Temp := -32768 }
                Cmp EAx, R9d
                CMovL RAx, R9
                @Over1:
               { Destination_Memory[ My_Index ] := Integer( Temp ) }
                StoSW
               { Until ( My_Index >= Indexer1 ) }
                Cmp R12d, R10d
                JL @Repeat1
              End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10', 'R11', 'R12' ];
             {$Else}
             {$IfDef Intel32}
             {$IfDef SpeedPascal}
              Asm
                ClD
                Mov ESi, Source
                Mov EDi, Destination
                Mov EBx, 32767
                !Repeat1:
                Mov EDx, Indexer2
                MovSX EAx, word ptr [ ESi ]
                MovZX EDx, byte ptr Volume[ EDx - 1 ]
                Add ESi, 2
                IMul EDx
                MovSX ECx, word ptr [ EDi ]
                SAR EAx, 8
                Add EAx, ECx
                Cmp EAx, EBx
                JL !Over1
                Mov EAx, EBx
                Jmp !Over2
                !Over1:
                Cmp EAx, -32768
                JG !Over2
                Mov EAx, -32768
                !Over2:
                StoSW
                Inc dword ptr Indexer2
                Mov EAx, Channels
                Cmp Indexer2, EAx
                JLE !Over
                Mov Indexer2, 1
                !Over:
                Inc dword ptr My_Index
                Mov EAx, Indexer1
                Cmp My_Index, EAx
                JL !Repeat1
              End;
             {$Else}
              Asm
                PushAD
                ClD
                Mov ESi, Source
                Mov EDi, Destination
                Mov EBx, 32767
               { Repeat }
                @Repeat1:
               { Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 ) + Destination_Memory[ My_Index ] }
                Mov EDx, Indexer2
                MovSX EAx, word ptr [ ESi ]
                MovZX EDx, byte ptr Volume[ EDx - 1 ]
                Add ESi, 2
                IMul EDx
                MovSX ECx, word ptr [ EDi ]
                SAR EAx, 8  (* IDiv 256 *)
                Add EAx, ECx
               { If Temp > 32767 then Temp := 32767 }
                Cmp EAx, EBx
                JL @Over1
                Mov EAx, EBx
                Jmp @Over2
               { else }
                @Over1:
               { If Temp < -32768 then Temp := -32768 }
                Cmp EAx, -32768
                JG @Over2
                Mov EAx, -32768
                @Over2:
               { Destination_Memory[ My_Index ] := Integer( Temp ) }
                StoSW
               { Inc( Indexer2 ) }
                Inc Indexer2
               { If Indexer2 > Channels then }
                Mov EAx, Channels
                Cmp Indexer2, EAx
                JLE @Over
               { Indexer2 := 1 }
                Mov Indexer2, 1
                @Over:
               { Inc( My_Index ) }
                Inc My_Index
               { Until ( My_Index >= Indexer1 ) }
                Mov EAx, Indexer1
                Cmp My_Index, EAx
                JL @Repeat1
                PopAD
              End;
             {$EndIf} {SP}
             {$Else}
             {$IfDef Arm32}
              Volume_Pointer := @Volume;
              Asm
                LdR R1, Destination
                LdR R2, My_Index
                LdR R3, Source
                LdR R5, Indexer1
                LdR R6, Indexer2
                LdR R7, Channels
                LdR R8, Volume_Pointer
                LdR R10, High_Value
                Sub R8, R8, #1
               (* Repeat *)
                .Loop1:
               (* Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8 ) + Destination_Memory[ My_Index ] *)
                LSL R9, R2, #1
                LdRSH R0, [ R3, R9 ]
                LdRB R4, [ R8, R6 ]
                Mul R0, R0, R4
                LdRSH R4, [ R1, R9 ]
                Add R0, R4, R0, ASR #8
               (* If Temp > 32767 then Temp := 32767 *)
                LdR R4, Low_Value
                Cmp R0, R10
                MovGt R0, R10
                BGE .LOver
               (* If Temp < -32768 then Temp := -32768 *)
                Cmp R0, R4
                MovLt R0, R4
                .LOver:
               (* Destination_Memory[ My_Index ] := Integer( Temp ) *)
                StRH R0, [ R1, R9 ]
               (* Inc( Indexer2 ) *)
                Add R6, R6, #1
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp R6, R7
                MovHi R6, #1
               (* Inc( My_Index ) *)
                Add R2, R2, #1
               (* Until ( My_Index >= Indexer1 ) *)
                Cmp R2, R5
                BLt .Loop1
              End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8', 'R9', 'R10' ];
             {$Else}
             {$IfDef Arm64}
              Volume_Pointer := @Volume;
              Asm
                LdR X1, Destination
                LdR W2, My_Index
                LdR X3, Source
                LdR W5, Indexer1
                LdR W6, Indexer2
                LdR W7, Channels
                LdR X8, Volume_Pointer
                LdR W10, High_Value
                LdR W11, Low_Value
                Sub X8, X8, #1
               (* Repeat *)
                .Loop1:
               (* Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8 ) + Destination_Memory[ My_Index ] *)
                LSL X9, X2, #1
                LdRSH W0, [ X3, X9 ]
                LdRB W12, [ X8, X6 ]
                LdRSH W4, [ X1, X9 ]
                Mul W0, W0, W12
               {$IfDef HasBug}
                .Long 0x0B802080  (* Add W0,W4,W0,ASR #8 *)
               {$Else}
                Add W0, W4, W0, ASR #8
               {$EndIf}
               (* If Temp > 32767 then Temp := 32767 *)
                Cmp W0, W10
                CSel W0, W0, W10, LE
               (* If Temp < -32768 then Temp := -32768 *)
                Cmp W0, W11
                CSel W0, W0, W11, GE
               (* Destination_Memory[ My_Index ] := Integer( Temp ) *)
                StRH W0, [ X1, X9 ]
               (* Inc( Indexer2 ) *)
                Add X6, X6, #1
               (* If Indexer2 > Channels then Indexer2 := 1 *)
                Cmp X6, X7
                B.Ls .LOver
                Mov X6, #1
                .LOver:
               (* Inc( My_Index ) *)
                Add X2, X2, #1
               (* Until ( My_Index >= Indexer1 ) *)
                Cmp X2, X5
                B.Lt .Loop1
              End [ 'W0', 'X1', 'X2', 'X3', 'W4', 'X5', 'X6', 'X7', 'X8', 'X9', 'X10', 'X11', 'W12' ];
             {$Else}
              Repeat
                Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) shr 8 ) + Destination_Memory[ My_Index ];
                If Temp > 32767
                  then
                    Temp := 32767
                  else
                    If Temp < -32768
                      then
                        Temp := -32768;
                Destination_Memory[ My_Index ] := Integer( Temp );
                Inc( Indexer2 );
                If Indexer2 > Channels
                  then
                    Indexer2 := 1;
                Inc( My_Index );
              Until ( My_Index >= Indexer1 );
             {$EndIf} {Arm64}
             {$EndIf} {Arm32}
             {$EndIf} {Intel32}
             {$EndIf} {AMD64}
             {$Else}
              For Indexer1 := 0 to Pred( ( Amount div 2 ) div Channels ) do
                For Indexer2 := 1 to Channels do
                  Begin
                    Temp := ( ( Source_Memory[ My_Index ] * Volume[ Indexer2 ] ) div 256 ) + Destination_Memory[ My_Index ];
                    If Temp > 32767
                      then
                        Temp := 32767
                      else
                        If Temp < -32768
                          then
                            Temp := -32768;
                    Destination_Memory[ My_Index ] := Integer( Temp );
                    Inc( My_Index );
                  End;
             {$EndIf} {Optimize}
            End;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Purge.

    This procedure cleans out the mixer
    element and resets it to empty.

***************************************)

    Procedure Purge( Var Element: Mixer_Element_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       (* No tracing for sake of speed *)
        With Element do
          Begin
            Loop := False;
            Amount_Left := 0;
            Buffer := Nil;
            Size := 0;
            Where := Nil;
            Volume := Nil;
            Frequency_Ratio := Float_Zero;
            Sample_Offset := Float_Zero;
            Status := Empty;
            Originator := Nil;
          End;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Mix it 8 bit.

    As previously defined.

***************************************)

    Procedure Mix_It8( Core_Buffer: Pointer; Buffer_Size: LongWord; Var Mixer: Mixer_Structure_Type; Channels: LongWord );
      Var
        Stream: LongInt;

     (* This procedure mixes the stream into the buffer *)
      Procedure Combiner( Var Element: Mixer_Element_Type );
        Var
          Work_Buffer: Pointer;
          Work_Size: LongWord;
          Done,
          Faster: Boolean;
        Begin
         (* No tracing for sake of speed *)
          With Element do
            Begin
              Faster := No_Volume_Change( Volume^, Channels );
              Work_Buffer := Core_Buffer;
              Work_Size := Buffer_Size;
             { Start the mixing }
              Repeat
                Done := True;
                If Amount_Left > Work_Size
                  then
                    Begin
                     { We do a full buffer dump here }
                      If Stream = 0
                        then
                          VolumeCopy8( Where^, Work_Buffer^, Work_Size, Volume^, Channels, Faster )
                        else
                          VolumeMix8( Where^, Work_Buffer^, Work_Size, Volume^, Channels, Faster );
                     { Adjust pointers for next pass }
                      Amount_Left := Amount_Left - Work_Size;
                     {$IfDef Intel32}
                      Where := Pointer( LongWord( Where ) + Work_Size );
                     {$Else}
                      Where := Where + Work_Size;
                     {$EndIf} {Intel32}
                    End
                  else
                    Begin
                     { We're doing a partual buffer dump then }
                      If Stream = 0
                        then
                          VolumeCopy8( Where^, Work_Buffer^, Amount_Left, Volume^, Channels, Faster )
                        else
                          VolumeMix8( Where^, Work_Buffer^, Amount_Left, Volume^, Channels, Faster );
                     { Adjust pointers for next pass }
                     {$IfDef Intel32}
                      Work_Buffer := Pointer( LongWord( Work_Buffer ) + Amount_Left );
                     {$Else}
                      Work_Buffer := Work_Buffer + Amount_Left;
                     {$EndIf}
                      Work_Size := Work_Size - Amount_Left;
                      If Loop
                        then
                          Begin
                           { Restart the sound again }
                            Where := Buffer;
                            Amount_Left := Size;
                           { And reloop to fill }
                            Done := ( Work_Size = 0 );
                          End
                        else
                          Begin
                           { Fill in the remaining buffer with quiet if necessary }
                            If ( Stream = 0 ) and ( Work_Size > 0 )
                              then
                                FillChar( Work_Buffer^, Work_Size, #0 );
                           { And signal that the stream is free }
                            Status := Empty;
                          End;
                    End;
              Until Done;
              Inc( Stream );
            End;
         (* No tracing for sake of speed *)
        End;

     (* This procedure mixes a frequency altered stream into the buffer *)
      Procedure Frequency_Combiner( Var Element: Mixer_Element_Type; L_Channels: LongWord );
        Var
          Local_Sample_Offset,
          Local_Frequency_Ratio: Double;
          Work_Buffer: Pointer;
         {$IfDef Arm}
          Volume_Pointer: Pointer;
         {$EndIf}
          My_Sample: ^Memory_Array8;
          Destination_Pointer: ^Byte;
          Work_Size,
          Work_Samples: LongWord;
          Temp,
          Indexer,
          Compare,
          My_Index,
          Sample_Size,
          Remapped_Offset: LongInt;
          Local_Volume: Volume_Array_Type;
          Done,
          Faster: Boolean;
        Begin
         (* No tracing for sake of speed *)
         { Use local variables for increased speed }
          Local_Volume := Element.Volume^;
          Faster := No_Volume_Change( Local_Volume, L_Channels );
          Work_Buffer := Core_Buffer;
          Work_Size := Buffer_Size;
          Sample_Size := L_Channels * 1;
          If Sample_Size <= 0
            then
              Exit;
          Work_Samples := Work_Size div Sample_Size;
          My_Sample := Element.Buffer;
          Local_Sample_Offset := Element.Sample_Offset;
          Local_Frequency_Ratio := Element.Frequency_Ratio;
          Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
          Compare := ( Element.Size - Sample_Size ) div 1;
         { Start the mixing }
          While Work_Samples > 0 do
            Begin
              Repeat
                Done := True;
                If Remapped_Offset < Compare
                  then
                    Begin
                      If Stream = 0
                        then
                          Begin
                           {$IfDef Optimize}
                            If Faster
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                    MovSXD RSi, Remapped_Offset
                                    MovSXD RCx, Sample_Size
                                    Mov RDi, Work_Buffer
                                    Add RSi, My_Sample
                                    ClD
                                    ShR RCx, 1
                                    JNC @Over1
                                    MovSB
                                    @Over1:
                                    ShR RCx, 1
                                    JNC @Over2
                                    MovSW
                                    @Over2:
                                    ShR RCx, 1
                                    JNC @Over3
                                    MovSD
                                    @Over3:
                                    JRCxZ @Done
                                    Rep
                                      MovSQ
                                    @Done:
                                  End [ 'RCx', 'RSi', 'RDi' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                  Asm
                                    Push ECx
                                    Push ESi
                                    Push EDi
                                    Mov ESi, Remapped_Offset
                                    Mov EDi, Work_Buffer
                                    Add ESi, My_Sample
                                    Mov ECx, Sample_Size
                                    ClD
                                    Rep
                                      MovSB
                                    Pop EDi
                                    Pop ESi
                                    Pop ECx
                                  End;
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                    LdR R0, Remapped_Offset
                                    LdR R1, Work_Buffer
                                    LdR R2, My_Sample
                                    LdR R3, Sample_Size
                                    Add R2, R0, R2
                                    .Loop:
                                    LdRB R0, [ R2 ], #1
                                    StRB R0, [ R1 ], #1
                                    SubS R3, R3, #1
                                    BGt .Loop
                                  End [ 'R0', 'R1', 'R2', 'R3' ];
                                 {$Else}
                                 {$IfDef Arm64}
{$IfDef Old}
                                  Asm
                                    LdRSW X0, Remapped_Offset
                                    LdR X1, Work_Buffer
                                    LdR X2, My_Sample
                                    LdR W3, Sample_Size
                                    Add X2, X2, X0
                                    TBZ W3, #0, .LOver1
                                    LdRB W0, [ X2 ], #1
                                    StRB W0, [ X1 ], #1
                                    Sub W3, W3, #1
                                    .LOver1:
                                    TBZ W3, #1, .LOver2
                                    LdRH W0, [ X2 ], #2
                                    StRH W0, [ X1 ], #2
                                    Sub W3, W3, #2
                                    .LOver2:
                                    TBZ W3, #2, .LOver3
                                    LdR W0, [ X2 ], #4
                                    StR W0, [ X1 ], #4
                                    Sub W3, W3, #4
                                    .LOver3:
                                    CBZ W3, .LDone
                                    .Loop:
                                    LdR X0, [ X2 ], #8
                                    StR X0, [ X1 ], #8
                                    SubS W3, W3, #8
                                    B.Gt .Loop
                                    .LDone:
                                  End [ 'X0', 'X1', 'X2', 'W3' ];
{$Else}
                                  Asm
                                    LdRSW X0, Remapped_Offset
                                    LdR X1, Work_Buffer
                                    LdR X2, My_Sample
                                    LdR W3, Sample_Size
                                    Add X2, X2, X0
                                    TBZ W3, #0, .LOver1
                                    LdRB W0, [ X2 ], #1
                                    Sub W3, W3, #1
                                    StRB W0, [ X1 ], #1
                                    .LOver1:
                                    TBZ W3, #1, .LOver2
                                    LdRH W0, [ X2 ], #2
                                    Sub W3, W3, #2
                                    StRH W0, [ X1 ], #2
                                    .LOver2:
                                    TBZ W3, #2, .LOver3
                                    LdR W0, [ X2 ], #4
                                    Sub W3, W3, #4
                                    StR W0, [ X1 ], #4
                                    .LOver3:
                                    TBZ W3, #3, .LOver4
                                    LdR X0, [ X2 ], #8
                                    Sub W3, W3, #8
                                    StR X0, [ X1 ], #8
                                    .LOver4:
                                    CBZ W3, .LDone
                                    .Loop:
                                    LdP X0, X4, [ X2 ], #16
                                    SubS W3, W3, #16
                                    StP X0, X4, [ X1 ], #16
                                    B.Gt .Loop
                                    .LDone:
                                  End [ 'X0', 'X1', 'X2', 'W3', 'X4' ];
{$EndIf}
                                 {$Else}
                                  Move( My_Sample^[ Remapped_Offset ], Work_Buffer^, Sample_Size )
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End
                              else
                                Begin
                                 { Otherwise we have to adjust the volume of the samples }
                                 {$IfDef AMD64}
                                  Asm
                                   { My_Index := Remapped_Offset }
                                    MovSXD RSi, Remapped_Offset
                                   { Destination_Pointer := Work_Buffer }
                                    Mov RDi, Work_Buffer
                                    Add RSi, My_Sample
                                    PrefetchW [ RDi ]
                                    Prefetch [ RSi ]
                                   { For Indexer := 1 to L_Channels do }
                                    Mov RCx, 1
                                    Mov R8d, L_Channels
                                    ClD
                                    @Index_Loop:
                                    Cmp ECx, R8d
                                    JG @Out
                                   { Temp := ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256; Inc( My_Index ) }
                                    LodSB
                                    Mul byte ptr Local_Volume[ RCx - 1 ]
                                   { Destination_Pointer^ := Byte( Temp ) }
                                    Mov [ RDi ], Ah (* Store result div 256 *)
                                   { Inc( Destination_Pointer ) }
                                    Inc RCx
                                    Inc RDi
                                    Jmp @Index_Loop
                                    @Out:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ESi, Remapped_Offset
                                    Mov EDi, Work_Buffer
                                    Add ESi, My_Sample
                                    Mov ECx, 1
                                    ClD
                                    !Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG !Out
                                    LodSB
                                    Mul byte ptr Local_Volume[ ECx - 1 ]
                                    Mov Al, Ah
                                    StoSB
                                    Inc ECx
                                    Jmp !Index_Loop
                                    !Out:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { My_Index := Remapped_Offset }
                                    Mov ESi, Remapped_Offset
                                   { Destination_Pointer := Work_Buffer }
                                    Mov EDi, Work_Buffer
                                    Add ESi, My_Sample
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    ClD
                                    @Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG @Out
                                   { Temp := ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 }
                                    LodSB
                                   { Inc( My_Index ) }
                                    Mul byte ptr Local_Volume[ ECx - 1 ]
                                    Mov Al, Ah  (* Div 256 *)
                                   { Destination_Pointer^ := Byte( Temp ) }
                                    StoSB
                                   { Inc( Destination_Pointer ) }
                                    Inc ECx
                                    Jmp @Index_Loop
                                    @Out:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR R0, Remapped_Offset
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR R1, Work_Buffer
                                    LdR R2, My_Sample
                                    LdR R3, L_Channels
                                    LdR R4, Volume_Pointer
                                    Add R0, R0, R2
                                    Sub R4, R4, #1
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov R2, #1
                                    Cmp R2, R3
                                    BGt .LOut
                                    .Loop1:
                                   (* Temp := ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 *)
                                   (* Inc( My_Index ) *)
                                    LdRB R5, [ R0 ], #1
                                    LdRB R6, [ R4, R2 ]
                                    Mul R5, R5, R6
                                    ASR R5, R5, #8
                                   (* Destination_Pointer^ := Byte( Temp ) *)
                                    StRB R5, [ R1 ], #1
                                   (* Inc( Destination_Pointer ) *)
                                    Add R2, R2, #1
                                    Cmp R2, R3
                                    BLE .Loop1
                                    .LOut:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdRSW X0, Remapped_Offset
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR X1, Work_Buffer
                                    LdR X2, My_Sample
                                    LdR W3, L_Channels
                                    LdR X4, Volume_Pointer
                                    Add X0, X0, X2
                                    Sub X4, X4, #1
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov W2, #1
                                    Cmp W2, W3
                                    B.Gt .LOut
                                    .Loop:
                                   (* Temp := ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 *)
                                   (* Inc( My_Index ) *)
                                    LdRB W5, [ X0 ], #1
                                    LdRB W6, [ X4, X2 ]
                                    Mul W5, W5, W6
                                    LSR W5, W5, #8
                                   (* Destination_Pointer^ := Byte( Temp ) *)
                                    StRB W5, [ X1 ], #1
                                   (* Inc( Destination_Pointer ) *)
                                    Add X2, X2, #1
                                    Cmp X2, X3
                                    B.LE .Loop
                                    .LOut:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6' ];
                                 {$Else}
                                  My_Index := Remapped_Offset;
                                  Destination_Pointer := Work_Buffer;
                                  For Indexer := 1 to L_Channels do
                                    Begin
                                      Temp := ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256;
                                      Destination_Pointer^ := Byte( Temp );
                                      Inc( My_Index );
                                      Inc( Destination_Pointer );
                                    End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                           {$Else}
                            VolumeCopy8( My_Sample^[ Remapped_Offset ], Work_Buffer^,
                                         Sample_Size, Element.Volume^, L_Channels, Faster );
                           {$EndIf} {Optimize}
                          End
                        else
                          Begin
                           {$IfDef Optimize}
                            If Faster
                              then
                                Begin
                                 { Simple addition without volume adjustment }
                                 {$IfDef AMD64}
{Untested beta code}
                                  Asm
                                   { My_Index := Remapped_Offset }
                                    MovSXD RSi, Remapped_Offset
                                   { Destination_Pointer := Work_Buffer }
                                    Mov RDi, Work_Buffer
                                    Add RSi, My_Sample
                                    PrefetchW [ RDi ]
                                    Prefetch [ RSi ]
                                    Mov R8w, 255
                                    Mov R9d, L_Channels
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    ClD
                                    @Index_Loop:
                                    Cmp ECx, R9d
                                    JG @Out
                                   { Temp := My_Sample^[ My_Index ] + Destination_Pointer^ }
                                    LodSB
                                    Add Al, [ RDi ]
                                   { If Temp > 255 then Temp := 255 }
                                    CMovC RAx, R8
                                   { Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) }
                                    StoSB
                                   { Inc( My_Index ) }
                                    Inc ECx
                                    Jmp @Index_Loop
                                    @Out:
                                  End [ 'RAx', 'RCx', 'RSi', 'RDi', 'R8', 'R9' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ESi, Remapped_Offset
                                    Mov EDi, Work_Buffer
                                    Add ESi, My_Sample
                                    Mov ECx, 1
                                    ClD
                                    !Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG !Out
                                    LodSB
                                    Add Al, [ EDi ]
                                    JNC !Over1
                                    Mov Al, 255
                                    !Over1:
                                    StoSB
                                    Inc ECx
                                    Jmp !Index_Loop
                                    !Out:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { My_Index := Remapped_Offset }
                                    Mov ESi, Remapped_Offset
                                   { Destination_Pointer := Work_Buffer }
                                    Mov EDi, Work_Buffer
                                    Add ESi, My_Sample
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    ClD
                                    @Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG @Out
                                   { Temp := My_Sample^[ My_Index ] + Destination_Pointer^ }
                                    LodSB
                                    Add Al, [ EDi ]
                                   { If Temp > 255 then Temp := 255 }
                                    JNC @Over1
                                    Mov Al, 255
                                    @Over1:
                                   { Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) }
                                    StoSB
                                   { Inc( My_Index ) }
                                    Inc ECx
                                    Jmp @Index_Loop
                                    @Out:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                    LdR R0, My_Sample
                                   (* My_Index := Remapped_Offset *)
                                    LdR R1, Remapped_Offset
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR R2, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov R3, #1
                                    LdR R4, L_Channels
                                    Cmp R3, R4
                                    BGt .LOut
                                    .Loop:
                                   (* Temp := My_Sample^[ My_Index ] + Destination_Pointer^ *)
                                    LdRB R6, [ R0, R1 ]
                                    LdRB R7, [ R2 ]
                                    Add R5, R6, R7
                                   (* If Temp > 255 then Temp := 255 *)
                                    Cmp R5, #255
                                    MovHi R5, #255
                                   (* Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) *)
                                    StRB R5, [ R2 ], #1
                                   (* Inc( My_Index ) *)
                                    Add R1, R1, #1
                                    Add R3, R3, #1
                                    Cmp R3, R4
                                    BLE .Loop
                                    .LOut:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
{Untested beta code}
Write( 'SoundBse-x ' );
                                  Asm
                                    LdR X0, My_Sample
                                   (* My_Index := Remapped_Offset *)
                                    LdRSW X1, Remapped_Offset
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR X2, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov W3, #1
                                    LdR W4, L_Channels
                                    Cmp W3, W4
                                    B.Gt .LOut
                                    Mov W8, #255
                                    .Loop:
                                   (* Temp := My_Sample^[ My_Index ] + Destination_Pointer^ *)
                                    LdRB W6, [ X0, X1 ]
                                    LdRB W7, [ X2 ]
                                    Add W5, W6, W7
                                   (* If Temp > 255 then Temp := 255 *)
                                    Cmp W5, W8
                                    CSel W5, W5, W8, Lt
                                   (* Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) *)
                                    StRB W5, [ X2 ], #1
                                   (* Inc( My_Index ) *)
                                    Add X1, X1, #1
                                    Add W3, W3, #1
                                    Cmp W3, W4
                                    B.LE .Loop
                                    .LOut:
                                  End [ 'X0', 'X1', 'X2', 'W3', 'W4', 'W5', 'W6', 'W7', 'W8' ];
                                 {$Else}
                                  My_Index := Remapped_Offset;
                                  Destination_Pointer := Work_Buffer;
                                  For Indexer := 1 to L_Channels do
                                    Begin
                                      Temp := My_Sample^[ My_Index ] + Destination_Pointer^;
                                      If Temp > 255
                                        then
                                          Temp := 255;
                                      Destination_Pointer^ := Byte( Temp );
                                      Inc( My_Index );
                                      Inc( Destination_Pointer );
                                    End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End
                              else
                                Begin
                                 { Otherwise we have to adjust the volume of the samples }
                                 {$IfDef AMD64}
                                  Asm
                                   { My_Index := Remapped_Offset }
                                    MovSXD RSi, Remapped_Offset
                                   { Destination_Pointer := Work_Buffer }
                                    Mov RDi, Work_Buffer
                                    Add RSi, My_Sample
                                    PrefetchW [ RDi ]
                                    Prefetch [ RSi ]
                                   { For Indexer := 1 to L_Channels do }
                                    Mov RCx, 1
                                    Mov R9d, L_Channels
                                    Mov R8w, 255
                                    ClD
                                    @Index_Loop:
                                    Cmp ECx, R9d
                                    JG @Out
                                   { Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                             Destination_Pointer^ }
                                    LodSB
                                    Mul byte ptr Local_Volume[ RCx - 1 ]
                                    Mov Al, Ah  (* Div 256 *)
                                    Add Al, [ RDi ]
                                   { If Temp > 255 then Temp := 255 }
                                    CMovC RAx, R8
                                   { Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) }
                                    StoSB
                                   { Inc( My_Index ) }
                                    Inc RCx
                                    Jmp @Index_Loop
                                    @Out:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    Mov ESi, Remapped_Offset
                                    Mov EDi, Work_Buffer
                                    Add ESi, My_Sample
                                    Mov ECx, 1
                                    ClD
                                    !Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG !Out
                                    LodSB
                                    Mul byte ptr Local_Volume[ ECx - 1 ]
                                    Mov Al, Ah
                                    Add Al, [ EDi ]
                                    JNC !Over1
                                    Mov Al, 255
                                    !Over1:
                                    StoSB
                                    Inc ECx
                                    Jmp !Index_Loop
                                    !Out:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                   { My_Index := Remapped_Offset }
                                    Mov ESi, Remapped_Offset
                                   { Destination_Pointer := Work_Buffer }
                                    Mov EDi, Work_Buffer
                                    Add ESi, My_Sample
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    ClD
                                    @Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG @Out
                                   { Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                             Destination_Pointer^ }
                                    LodSB
                                    Mul byte ptr Local_Volume[ ECx - 1 ]
                                    Mov Al, Ah  (* Div 256 *)
                                    Add Al, [ EDi ]
                                   { If Temp > 255 then Temp := 255 }
                                    JNC @Over1
                                    Mov Al, 255
                                    @Over1:
                                   { Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) }
                                    StoSB
                                   { Inc( My_Index ) }
                                    Inc ECx
                                    Jmp @Index_Loop
                                    @Out:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR R0, Remapped_Offset
                                    LdR R2, My_Sample
                                    LdR R3, L_Channels
                                    LdR R4, Volume_Pointer
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR R1, Work_Buffer
                                    Sub R4, R4, #1
                                    Add R0, R0, R2
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov R2, #1
                                    .Loop:
                                    Cmp R2, R3
                                    BGt .LOut
                                   (* Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                             Destination_Pointer^ *)
                                    LdRB R5, [ R0 ], #1
                                    LdRB R6, [ R4, R2 ]
                                    Mul R5, R5, R6
                                    LdRB R6, [ R1 ]
                                    Add R5, R6, R5, ASR #8
                                   (* If Temp > 255 then Temp := 255 *)
                                    Cmp R5, #255
                                    MovHi R5, #255
                                   (* Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) *)
                                    StRB R5, [ R1 ], #1
                                   (* Inc( My_Index ) *)
                                    Add R2, R2, #1
                                    B .Loop
                                    .LOut:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdRSW X0, Remapped_Offset
                                    LdR X2, My_Sample
                                    LdR W3, L_Channels
                                    LdR X4, Volume_Pointer
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR X1, Work_Buffer
                                    Sub X4, X4, #1
                                    Add X0, X0, X2
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov W2, #1
                                    Mov W7, #255
                                     .Loop:
                                    Cmp W2, W3
                                    B.Gt .LOut
                                   (* Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                             Destination_Pointer^ *)
                                    LdRB W5, [ X0 ], #1
                                    LdRB W8, [ X4, X2 ]
                                    LdRB W6, [ X1 ]
                                    Mul W5, W5, W8
                                   {$IfDef HasBug}
                                    .Long 0x0B8520C5  (* Add W5,W6,W5,ASR #8 *)
                                   {$Else}
                                    Add W5, W6, W5, ASR #8
                                   {$EndIf}
                                   (* If Temp > 255 then Temp := 255 *)
                                    Cmp W5, W7
                                    CSel W5, W5, W7, Lt
                                   (* Destination_Pointer^ := Byte( Temp ); Inc( Destination_Pointer ) *)
                                    StRB W5, [ X1 ], #1
                                   (* Inc( My_Index ) *)
                                    Add W2, W2, #1
                                    B .Loop
                                    .LOut:
                                  End [ 'X0', 'X1', 'X2', 'W3', 'X4', 'W5', 'W6', 'W7', 'W8' ];
                                 {$Else}
                                  My_Index := Remapped_Offset;
                                  Destination_Pointer := Work_Buffer;
                                  For Indexer := 1 to L_Channels do
                                    Begin
                                      Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                              Destination_Pointer^;
                                      If Temp > 255
                                        then
                                          Temp := 255;
                                      Destination_Pointer^ := Byte( Temp );
                                      Inc( My_Index );
                                      Inc( Destination_Pointer );
                                    End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                           {$Else}
                            VolumeMix8( My_Sample^[ Remapped_Offset ], Work_Buffer^,
                                        Sample_Size, Element.Volume^, L_Channels, Faster );
                           {$EndIf} {Optimize}
                          End;
                     {$IfDef Optimize}
                     {$IfDef AMD64}
                      Asm
                       { Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio }
                        MovSD Xmm0, Local_Sample_Offset
                        AddSD Xmm0, Local_Frequency_Ratio
                        MovSD Local_Sample_Offset, Xmm0
                        CvtSD2SI EAx, Xmm0
                       { Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels }
                        Mul L_Channels
                        Mov Remapped_Offset, EAx
                      End [ 'RAx', 'RDx', 'Xmm0' ];
                     {$Else}
                     {$IfDef Intel32}
                     {$IfDef SpeedPascal}
                      Asm
                        FLd Local_Sample_Offset
                        FLd Local_Frequency_Ratio
                        FAdd
                        FSt Local_Sample_Offset
                        FIStP Temp
                        Mov EAx, L_Channels
                        FWait
                        Mul dword ptr Temp
                        Mov Remapped_Offset, EAx
                      End;
                     {$Else}
                      Asm
                        Push EAx
                        Push EDx
                       { Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio }
                        FLd Local_Sample_Offset
                        FAdd Local_Frequency_Ratio
                        FSt Local_Sample_Offset
                        FIStP Temp
                       { Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels }
                        Mov EAx, L_Channels
                        FWait
                        Mul dword ptr Temp
                        Mov Remapped_Offset, EAx
                        Pop EDx
                        Pop EAx
                      End;
                     {$EndIf} {SP}
                     {$Else}
                     {$IfDef Arm32}
                     {$IfDef VFP}
                      Asm
                       (* Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio *)
                        FLdD D0, Local_Sample_Offset
                        FLdD D1, Local_Frequency_Ratio
                        FAddD D0, D0, D1
                        FStD D0, Local_Sample_Offset
                       (* Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels *)
                        FToSID S0, D0
                        LdR R0, L_Channels
                        FMRS R1, S0
                        Mul R0, R0, R1
                        StR R0, Remapped_Offset
                      End [ 'R0', 'R1', 'D0', 'D1' ];
                     {$Else}
                      Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio;
                      Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
                     {$EndIf} {VFP}
                     {$Else}
                     {$IfDef Arm64}
                      Asm
                       (* Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio *)
                        LdR D0, Local_Sample_Offset
                        LdR D1, Local_Frequency_Ratio
                        FAdd D0, D0, D1
                       (* Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels *)
                        LdR W0, L_Channels
                        StR D0, Local_Sample_Offset
                        FCvTZS W1, D0
                        Mul W0, W0, W1
                        StR W0, Remapped_Offset
                      End [ 'X0', 'X1', 'D0', 'D1' ];
                     {$Else}
                      Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio;
                      Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
                     {$EndIf} {Arm64}
                     {$EndIf} {Arm32}
                     {$EndIf} {Intel32}
                     {$EndIf} {AMD64}
                     {$Else}
                      Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio;
                      Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
                     {$EndIf} {Optimize}
                    End
                  else
                    If Element.Loop
                      then
                        Begin
                         { Restart the sound again }
                          Local_Sample_Offset := Float_Zero;
                          Remapped_Offset := 0;
                          Done := False;
                        End
                      else
                        If Stream = 0
                          then
                            Begin
                             { Fill the remaining buffer with silence and leave }
                              FillChar( Work_Buffer^, Work_Size, #0 );
                              Element.Status := Empty;
                              Inc( Stream );
                              Exit;
                            End;
              Until Done;
             {$IfDef Intel32}
              Work_Buffer := Pointer( LongWord( Work_Buffer ) + Sample_Size );
             {$Else}
              Work_Buffer := Work_Buffer + Sample_Size;
             {$EndIf}
              Work_Size := Work_Size - Sample_Size;
              Dec( Work_Samples );
            End;
          Inc( Stream );
          Element.Sample_Offset := Local_Sample_Offset;
         (* No tracing for sake of speed *)
        End;

      Var
        Indexer,
        My_Result,
        Mixing_Streams: LongInt;
      Begin
       (* No tracing for sake of speed *)
       { First determine how many streams are mixing }
        Mixing_Streams := 0;
        For Indexer := 0 to Max_Mixes do
          Case Mixer[ Indexer ].Status of
            Mixing:
              Inc( Mixing_Streams );
            Purging:
              Purge( Mixer[ Indexer ] );
          End; {case}
       { If no streams are mixing, simply fill the buffer with silence }
        If Mixing_Streams = 0
          then
            FillChar( Core_Buffer^, Buffer_Size, #0 )
          else
            Begin
             { Otherwise we have to do some mixing }
             {$IfDef MixSemaphore}
              My_Result := Request_Mutex_Semaphore( Global_Mix );
             {$EndIf}
              Stream := 0;
              For Indexer := 0 to Max_Mixes do
                Case Mixer[ Indexer ].Status of
                  Mixing:
                    If Mixer[ Indexer ].Frequency_Ratio = Float_Zero
                      then
                        Combiner( Mixer[ Indexer ] )
                      else
                        Frequency_Combiner( Mixer[ Indexer ], Channels );
                  Purging:
                    Purge( Mixer[ Indexer ] );
                End; {case}
             { We're done with the mixing }
             {$IfDef MixSemaphore}
              My_Result := Release_Mutex_Semaphore( Global_Mix );
             {$EndIf}
            End;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Mix it 16 bit.

    As previously defined.

***************************************)

    Procedure Mix_It16( Core_Buffer: Pointer; Buffer_Size: LongWord; Var Mixer: Mixer_Structure_Type; Channels: LongWord );
      Var
        Stream: LongInt;

     (* This procedure mixes the stream into the buffer *)
      Procedure Combiner( Var Element: Mixer_Element_Type );
        Var
          Work_Buffer: Pointer;
          Work_Size: LongWord;
          Done,
          Faster: Boolean;
        Begin
         (* No tracing for sake of speed *)
          With Element do
            Begin
              Faster := No_Volume_Change( Volume^, Channels );
              Work_Buffer := Core_Buffer;
              Work_Size := Buffer_Size;
             { Start the mixing }
              Repeat
                Done := True;
                If Amount_Left > Work_Size
                  then
                    Begin
                     { We do a full buffer dump here }
                      If Stream = 0
                        then
                          VolumeCopy16( Where^, Work_Buffer^, Work_Size, Volume^, Channels, Faster )
                        else
                          VolumeMix16( Where^,  Work_Buffer^, Work_Size, Volume^, Channels, Faster );
                     { Adjust pointers for next pass }
                      Amount_Left := Amount_Left - Work_Size;
                     {$IfDef Intel32}
                      Where := Pointer( LongWord( Where ) + Work_Size );
                     {$Else}
                      Where := Where + Work_Size;
                     {$EndIf}
                    End
                  else
                    Begin
                     { We're doing a partual buffer dump then }
                      If Stream = 0
                        then
                          VolumeCopy16( Where^, Work_Buffer^, Amount_Left, Volume^, Channels, Faster )
                        else
                          VolumeMix16( Where^, Work_Buffer^, Amount_Left, Volume^, Channels, Faster );
                     { Adjust pointers for next pass }
                     {$IfDef Intel32}
                      Work_Buffer := Pointer( LongWord( Work_Buffer ) + Amount_Left );
                     {$Else}
                      Work_Buffer := Work_Buffer + Amount_Left;
                     {$EndIf}
                      Work_Size := Work_Size - Amount_Left;
                      If Loop
                        then
                          Begin
                           { Restart the sound again }
                            Where := Buffer;
                            Amount_Left := Size;
                           { And reloop to fill }
                            Done := ( Work_Size = 0 );
                          End
                        else
                          Begin
                           { Fill in the remaining buffer with quiet if necessary }
                            If ( Stream = 0 ) and ( Work_Size > 0 )
                              then
                                FillChar( Work_Buffer^, Work_Size, #0 );
                           { And signal that the stream is free }
                            Status := Empty;
                          End;
                    End;
              Until Done;
              Inc( Stream );
            End;
         (* No tracing for sake of speed *)
        End;

     (* This procedure mixes a frequency altered stream into the buffer *)
      Procedure Frequency_Combiner( Var Element: Mixer_Element_Type; L_Channels: LongWord );
        Var
          Local_Sample_Offset,
          Local_Frequency_Ratio: Double;
          Work_Buffer: Pointer;
         {$IfDef Arm}
          Volume_Pointer: Pointer;
         {$EndIf}
          My_Sample: ^Memory_Array16;
          Destination_Pointer: ^Integer;
          Work_Size,
          Work_Samples: LongWord;
          Temp,
          Indexer,
          Compare,
          My_Index,
          Sample_Size,
          Remapped_Offset: LongInt;
         {$IfDef Arm}
          Low_Value,
          High_Value: LongInt;
         {$EndIf}
          Local_Volume: Volume_Array_Type;
          Done,
          Faster: Boolean;
        Begin
         (* No tracing for sake of speed *)
         { Use local variables for increased speed }
          Local_Volume := Element.Volume^;
          Faster := No_Volume_Change( Local_Volume, L_Channels );
          Work_Buffer := Core_Buffer;
          Work_Size := Buffer_Size;
          Sample_Size := L_Channels * 2;
          If Sample_Size <= 0
            then
              Exit;
          Work_Samples := Work_Size div Sample_Size;
          My_Sample := Element.Buffer;
          Local_Sample_Offset := Element.Sample_Offset;
          Local_Frequency_Ratio := Element.Frequency_Ratio;
          Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
          Compare := ( Element.Size - Sample_Size ) div 2;
         { Start the mixing }
          While Work_Samples > 0 do
            Begin
              Repeat
                Done := True;
                If Remapped_Offset < Compare
                  then
                    Begin
                      If Stream = 0
                        then
                          Begin
                           {$IfDef Optimize}
                            If Faster
                              then
                                Begin
                                 {$IfDef AMD64}
                                  Asm
                                    Mov RSi, My_Sample
                                    Mov RDi, Work_Buffer
                                    MovSXD RAx, Remapped_Offset
                                    MovSXD RCx, Sample_Size
                                    LEA RSi, [ RSi + RAx * 2 ]
                                    ClD
                                    ShR RCx, 1
                                    JNC @Over1
                                    MovSB
                                    @Over1:
                                    ShR RCx, 1
                                    JNC @Over2
                                    MovSW
                                    @Over2:
                                    ShR RCx, 1
                                    JNC @Over3
                                    MovSD
                                    @Over3:
                                    JRCxZ @Done
                                    Rep
                                      MovSQ
                                    @Done:
                                  End [ 'RAx', 'RCx', 'RSi', 'RDi' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                  Asm
                                    Push EAx
                                    Push ECx
                                    Push ESi
                                    Push EDi
                                    Mov ESi, My_Sample
                                    Mov EDi, Work_Buffer
                                    Mov EAx, Remapped_Offset
                                    Mov ECx, Sample_Size
                                    LEA ESi, [ ESi + EAx * 2 ]
                                    ClD
                                    Rep
                                      MovSB
                                    Pop EDi
                                    Pop ESi
                                    Pop ECx
                                    Pop EAx
                                  End;
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                    LdR R0, Remapped_Offset
                                    LdR R1, Work_Buffer
                                    LdR R2, My_Sample
                                    LdR R3, Sample_Size
                                    Add R2, R2, R0, LSL #1
                                    .Loop:
                                    LdRB R0, [ R2 ], #1
                                    StRB R0, [ R1 ], #1
                                    SubS R3, R3, #1
                                    BGt .Loop
                                  End [ 'R0', 'R1', 'R2', 'R3' ];
                                 {$Else}
                                 {$IfDef Arm64}
{$IfDef Old}
                                  Asm
                                    LdRSW X0, Remapped_Offset
                                    LdR X1, Work_Buffer
                                    LdR X2, My_Sample
                                    LdR W3, Sample_Size
                                    Add X2, X2, X0, LSL #1
                                    Cmp W3, WZR
                                    B.LE .LDone
                                    TBZ W3, #0, .LOver1
                                    LdRB W0, [ X2 ], #1
                                    StRB W0, [ X1 ], #1
                                    Sub W3, W3, #1
                                    .LOver1:
                                    TBZ W3, #1, .LOver2
                                    LdRH W0, [ X2 ], #2
                                    StRH W0, [ X1 ], #2
                                    Sub W3, W3, #2
                                    .LOver2:
                                    TBZ W3, #2, .LOver3
                                    LdR W0, [ X2 ], #4
                                    StR W0, [ X1 ], #4
                                    Sub W3, W3, #4
                                    .LOver3:
                                    CBZ W3, .LDone
                                    .Loop:
                                    LdR X0, [ X2 ], #8
                                    StR X0, [ X1 ], #8
                                    SubS W3, W3, #8
                                    B.Gt .Loop
                                    .LDone:
                                  End [ 'X0', 'X1', 'X2', 'X3' ];
{$Else}
                                  Asm
                                    LdRSW X0, Remapped_Offset
                                    LdR X1, Work_Buffer
                                    LdR X2, My_Sample
                                    LdR W3, Sample_Size
                                    Add X2, X2, X0, LSL #1
                                    Cmp W3, WZR
                                    B.LE .LDone
                                    TBZ W3, #0, .LOver1
                                    LdRB W0, [ X2 ], #1
                                    Sub W3, W3, #1
                                    StRB W0, [ X1 ], #1
                                    .LOver1:
                                    TBZ W3, #1, .LOver2
                                    LdRH W0, [ X2 ], #2
                                    Sub W3, W3, #2
                                    StRH W0, [ X1 ], #2
                                    .LOver2:
                                    TBZ W3, #2, .LOver3
                                    LdR W0, [ X2 ], #4
                                    Sub W3, W3, #4
                                    StR W0, [ X1 ], #4
                                    .LOver3:
                                    TBZ W3, #3, .LOver4
                                    LdR X0, [ X2 ], #8
                                    Sub W3, W3, #8
                                    StR X0, [ X1 ], #8
                                    .LOver4:
                                    CBZ W3, .LDone
                                    .Loop:
                                    LdP X0, X4, [ X2 ], #16
                                    SubS W3, W3, #16
                                    StP X0, X4, [ X1 ], #16
                                    B.Gt .Loop
                                    .LDone:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
{$EndIf}
                                 {$Else}
                                  Move( My_Sample^[ Remapped_Offset ], Work_Buffer^, Sample_Size )
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End
                              else
                                Begin
                                 { Otherwise we have to adjust the volume of the samples }
                                 {$IfDef AMD64}
                                  Asm
                                    ClD
                                   { My_Index := Remapped_Offset }
                                    Mov RSi, My_Sample
                                    MovSXD RAx, Remapped_Offset
                                    LEA RSi, [ RSi + RAx * 2 ]
                                   { Destination_Pointer := Work_Buffer }
                                    Mov RDi, Work_Buffer
                                    Prefetch [ RSi ]
                                    PrefetchW [ RDi ]
                                   { For Indexer := 1 to L_Channels do }
                                    Mov RCx, 1
                                    Mov R8d, L_Channels
                                    @Index_Loop:
                                    Cmp ECx, R8d
                                    JG @Out
                                   { Temp := ( Local_Volume[ Indexer ] * My_Sample^[ My_Index ] ) div 256 }
                                    MovZX EAx, byte ptr Local_Volume[ RCx - 1 ]
                                    MovSX EBx, word ptr [ RSi ]
                                   { Inc( My_Index ) }
                                    Inc RCx
                                    IMul EBx
                                    LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                                    SAR EAx, 8  (* Div 256 *)
                                   { Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) }
                                    StoSW
                                    Jmp @Index_Loop
                                    @Out:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    ClD
                                    Mov ESi, My_Sample
                                    Mov EAx, Remapped_Offset
                                    LEA ESi, [ ESi + EAx * 2 ]
                                    Mov EDi, Work_Buffer
                                    Mov ECx, 1
                                    !Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG !Out
                                    MovZX EAx, byte ptr Local_Volume[ ECx - 1 ]
                                    MovSX EBx, word ptr [ ESi ]
                                    IMul EBx
                                    SAR EAx, 8
                                    StoSW
                                    Add ESi, 2
                                    Inc ECx
                                    Jmp !Index_Loop
                                    !Out:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                    ClD
                                   { My_Index := Remapped_Offset }
                                    Mov ESi, My_Sample
                                    Mov EAx, Remapped_Offset
                                    LEA ESi, [ ESi + EAx * 2 ]
                                   { Destination_Pointer := Work_Buffer }
                                    Mov EDi, Work_Buffer
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    @Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG @Out
                                   { Temp := ( Local_Volume[ Indexer ] * My_Sample^[ My_Index ] ) div 256 }
                                    MovZX EAx, byte ptr Local_Volume[ ECx - 1 ]
                                    MovSX EBx, word ptr [ ESi ]
                                    IMul EBx
                                    SAR EAx, 8  (* Div 256 *)
                                   { Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) }
                                    StoSW
                                   { Inc( My_Index ) }
                                    Add ESi, 2
                                    Inc ECx
                                    Jmp @Index_Loop
                                    @Out:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR R0, My_Sample
                                    LdR R1, Remapped_Offset
                                    Add R0, R0, R1, LSL #1
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR R1, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov R2, #1
                                    LdR R3, L_Channels
                                    LdR R4, Volume_Pointer
                                    Sub R4, R4, #1
                                    .Loop:
                                    Cmp R2, R3
                                    BGt .LOut
                                   (* Temp := ( Local_Volume[ Indexer ] * My_Sample^[ My_Index ] ) div 256 *)
                                    LdRB R5, [ R4, R2 ]
                                    LdRSH R6, [ R0 ], #2
                                    Mul R5, R5, R6
                                    ASR R5, R5, #8
                                   (* Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) *)
                                    StRH R5, [ R1 ], #2
                                   (* Inc( My_Index ) *)
                                    Add R2, R2, #1
                                    B .Loop
                                    .LOut:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR X0, My_Sample
                                    LdRSW X1, Remapped_Offset
                                    Add X0, X0, X1, LSL #1
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR X1, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov X2, #1
                                    LdR W3, L_Channels
                                    LdR X4, Volume_Pointer
                                    Sub X4, X4, #1
                                    .Loop:
                                    Cmp X2, X3
                                    B.Gt .LOut
                                   (* Temp := ( Local_Volume[ Indexer ] * My_Sample^[ My_Index ] ) div 256 *)
                                    LdRB W5, [ X4, X2 ]
                                    LdRSH X6, [ X0 ], #2
                                    Mul W5, W5, W6
                                    ASR W5, W5, #8
                                   (* Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) *)
                                    StRH W5, [ X1 ], #2
                                   (* Inc( My_Index ) *)
                                    Add X2, X2, #1
                                    B .Loop
                                    .LOut:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6' ];
                                 {$Else}
                                  My_Index := Remapped_Offset;
                                  Destination_Pointer := Work_Buffer;
                                  For Indexer := 1 to L_Channels do
                                    Begin
                                      Temp := ( Local_Volume[ Indexer ] * My_Sample^[ My_Index ] ) div 256;
                                      Destination_Pointer^ := Integer( Temp );
                                      Inc( My_Index );
                                      Inc( Destination_Pointer, 2 );
                                    End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                           {$Else}
                            VolumeCopy16( My_Sample^[ Remapped_Offset ], Work_Buffer^,
                                          Sample_Size, Element.Volume^, L_Channels, Faster )
                           {$EndIf} {Optimize}
                          End
                        else
                          Begin
                           {$IfDef Optimize}
                           {$IfDef Arm}
                            Low_Value := -32768;
                            High_Value := 32767;
                           {$EndIf}
                            If Faster
                              then
                                Begin
                                 { Simple addition without volume adjustment }
                                 {$IfDef AMD64}
{Untested beta code}
                                  Asm
                                    ClD
                                   { My_Index := Remapped_Offset }
                                    Mov RSi, My_Sample
                                    MovSXD RAx, Remapped_Offset
                                    LEA RSi, [ RSi + RAx * 2 ]
                                   { Destination_Pointer := Work_Buffer }
                                    Mov RDi, Work_Buffer
                                    Prefetch [ RSi ]
                                    Prefetch [ RDi ]
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    Mov R8d, 32767
                                    Mov R9d, -32768
                                    Mov R10d, L_Channels
                                    @Index_Loop:
                                    Cmp ECx, R10d
                                    JG @Out
                                   { Temp := My_Sample^[ My_Index ] + Destination_Pointer^ }
                                    MovSX EAx, word ptr [ RSi ]
                                    MovSX EBx, word ptr [ RDi ]
                                   {  Inc( My_Index ) }
                                    LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                                    Add EAx, EBx
                                    Inc ECx
                                   { If Temp > 32767 then Temp := 32767 }
                                    Cmp EAx, R8d
                                    CMovG RAx, R8
                                    JGE @Over1
                                   { else If Temp < -32768 then Temp := -32768 }
                                    Cmp EAx, R9d
                                    CMovL RAx, R9
                                    @Over1:
                                   { Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) }
                                    StoSW
                                    Jmp @Index_Loop
                                    @Out:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    ClD
                                    Mov ESi, My_Sample
                                    Mov EAx, Remapped_Offset
                                    LEA ESi, [ ESi + EAx * 2 ]
                                    Mov EDi, Work_Buffer
                                    Mov ECx, 1
                                    Mov EDx, 32767
                                    !Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG !Out
                                    MovSX EAx, word ptr [ ESi ]
                                    MovSX EBx, word ptr [ EDi ]
                                    Add EAx, EBx
                                    Cmp EAx, EDx
                                    JLE !Over1
                                    Mov EAx, EDx
                                    Jmp !Over2
                                    !Over1:
                                    Cmp EAx, -32768
                                    JGE !Over2
                                    Mov EAx, -32768
                                    !Over2:
                                    StoSW
                                    Add ESi, 2
                                    Inc ECx
                                    Jmp !Index_Loop
                                    !Out:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                    ClD
                                   { My_Index := Remapped_Offset }
                                    Mov ESi, My_Sample
                                    Mov EAx, Remapped_Offset
                                    LEA ESi, [ ESi + EAx * 2 ]
                                   { Destination_Pointer := Work_Buffer }
                                    Mov EDi, Work_Buffer
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    Mov EDx, 32767
                                    @Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG @Out
                                   { Temp := My_Sample^[ My_Index ] + Destination_Pointer^ }
                                    MovSX EAx, word ptr [ ESi ]
                                    MovSX EBx, word ptr [ EDi ]
                                    Add EAx, EBx
                                   { If Temp > 32767 then Temp := 32767 }
                                    Cmp EAx, EDx
                                    JLE @Over1
                                    Mov EAx, EDx
                                    Jmp @Over2
                                    @Over1:
                                   { else If Temp < -32768 then Temp := -32768 }
                                    Cmp EAx, -32768
                                    JGE @Over2
                                    Mov EAx, -32768
                                    @Over2:
                                   { Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) }
                                    StoSW
                                   { Inc( My_Index ) }
                                    Add ESi, 2
                                    Inc ECx
                                    Jmp @Index_Loop
                                    @Out:
                                    PopAD
                                  End;
                                 {$EndIf} {SP}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR R0, My_Sample
                                    LdR R1, Remapped_Offset
                                    Add R0, R0, R1, LSL #1
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR R1, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov R2, #1
                                    LdR R3, L_Channels
                                    LdR R6, High_Value
                                    LdR R7, Low_Value
                                    .Loop:
                                    Cmp R2, R3
                                    BGt .LOut
                                   (* Temp := My_Sample^[ My_Index ] + Destination_Pointer^ *)
                                    LdRSH R4, [ R0 ], #2
                                    LdRSH R5, [ R1 ]
                                    Add R4, R4, R5
                                   (* If Temp > 32767 then Temp := 32767 *)
                                    Cmp R4, R6
                                    MovGt R4, R6
                                    BGE .LOver
                                   (* else If Temp < -32768 then Temp := -32768 *)
                                    Cmp R4, R7
                                    MovLt R4, R7
                                    .LOver:
                                   (* Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) *)
                                    StRH R4, [ R1 ], #2
                                   (* Inc( My_Index ) *)
                                    Add R2, R2, #1
                                    B .Loop
                                    .LOut:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7' ];
                                 {$Else}
                                 {$IfDef Arm64}
{Untested beta code}
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR X0, My_Sample
                                    LdRSW X1, Remapped_Offset
                                    Add X0, X0, X1, LSL #1
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR X1, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    Mov X2, #1
                                    LdR W3, L_Channels
                                    LdR W6, High_Value
                                    LdR W7, Low_Value
                                    .Loop:
                                    Cmp W2, W3
                                    B.Gt .LOut
                                   (* Temp := My_Sample^[ My_Index ] + Destination_Pointer^ *)
                                    LdRSH W4, [ X0 ], #2
                                    LdRSH W5, [ X1 ]
                                    Add W4, W4, W5
                                   (* If Temp > 32767 then Temp := 32767 *)
                                    Cmp W4, W6
                                    CSel W4, W4, W6, LE
                                   (* If Temp < -32768 then Temp := -32768 *)
                                    Cmp W4, W7
                                    CSel W4, W4, W7, GE
                                   (* Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) *)
                                    StRH W4, [ X1 ], #2
                                   (* Inc( My_Index ) *)
                                    Add X2, X2, #1
                                    B .Loop
                                    .LOut:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'X5', 'X6', 'X7' ];
                                 {$Else}
                                  My_Index := Remapped_Offset;
                                  Destination_Pointer := Work_Buffer;
                                  For Indexer := 1 to L_Channels do
                                    Begin
                                      Temp := My_Sample^[ My_Index ] + Destination_Pointer^;
                                      If Temp > 32767
                                        then
                                          Temp := 32767
                                        else
                                          If Temp < -32768
                                            then
                                              Temp := -32768;
                                      Destination_Pointer^ := Integer( Temp );
                                      Inc( My_Index );
                                      Inc( Destination_Pointer, 2 );
                                    End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End
                              else
                                Begin
                                 { Otherwise we have to adjust the volume of the samples }
                                 {$IfDef AMD64}
                                  Asm
                                   { My_Index := Remapped_Offset }
                                    Mov RSi, My_Sample
                                    MovSXD RAx, Remapped_Offset
                                    LEA RSi, [ RSi + RAx * 2 ]
                                   { Destination_Pointer := Work_Buffer }
                                    Mov RDi, Work_Buffer
                                    Prefetch [ RSi ]
                                    Prefetch [ RDi ]
                                   { For Indexer := 1 to L_Channels do }
                                    Mov RCx, 1
                                    Mov R8d, 32767
                                    Mov R9d, -32768
                                    Mov R10d, L_Channels
                                    Cld
                                    @Index_Loop:
                                    Cmp ECx, R10d
                                    JG @Out
                                   { Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                             Destination_Pointer^ }
                                    MovSX EAx, word ptr [ RSi ]
                                    MovZX EDx, byte ptr Local_Volume[ RCx - 1 ]
                                    MovSX EBx, word ptr [ RDi ]
                                    IMul EDx
                                   { Inc( My_Index ) }
                                    LEA RSi, [ RSi + 2 ]  { Add RSi, 2 }
                                    SAR EAx, 8  (* Div 256 *)
                                    Inc RCx
                                    Add EAx, EBx
                                   { If Temp > 32767 then Temp := 32767 }
                                    Cmp EAx, R8d
                                    CMovG RAx, R8
                                    JGE @Over1
                                   { else If Temp < -32768 then Temp := -32768 }
                                    Cmp EAx, R9d
                                    CMovL RAx, R9
                                    @Over1:
                                   { Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) }
                                    StoSW
                                    Jmp @Index_Loop
                                    @Out:
                                  End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'RDi', 'R8', 'R9', 'R10' ];
                                 {$Else}
                                 {$IfDef Intel32}
                                 {$IfDef SpeedPascal}
                                  Asm
                                    ClD
                                    Mov ESi, My_Sample
                                    Mov EAx, Remapped_Offset
                                    LEA ESi, [ ESi + EAx * 2 ]
                                    Mov EDi, Work_Buffer
                                    Mov ECx, 1
                                    !Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG !Out
                                    MovSX EAx, word ptr [ ESi ]
                                    MovZX EDx, byte ptr Local_Volume[ ECx - 1 ]
                                    MovSX EBx, word ptr [ EDi ]
                                    IMul EDx
                                    SAR EAx, 8
                                    Add EAx, EBx
                                    Cmp EAx, 32767
                                    JLE !Over1
                                    Mov EAx, 32767
                                    Jmp !Over2
                                    !Over1:
                                    Cmp EAx, -32768
                                    JGE !Over2
                                    Mov EAx, -32768
                                    !Over2:
                                    StoSW
                                    Add ESi, 2
                                    Inc ECx
                                    Jmp !Index_Loop
                                    !Out:
                                  End;
                                 {$Else}
                                  Asm
                                    PushAD
                                    Cld
                                   { My_Index := Remapped_Offset }
                                    Mov ESi, My_Sample
                                    Mov EAx, Remapped_Offset
                                    LEA ESi, [ ESi + EAx * 2 ]
                                   { Destination_Pointer := Work_Buffer }
                                    Mov EDi, Work_Buffer
                                   { For Indexer := 1 to L_Channels do }
                                    Mov ECx, 1
                                    @Index_Loop:
                                    Cmp ECx, L_Channels
                                    JG @Out
                                   { Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                             Destination_Pointer^ }
                                    MovSX EAx, word ptr [ ESi ]
                                    MovZX EDx, byte ptr Local_Volume[ ECx - 1 ]
                                    MovSX EBx, word ptr [ EDi ]
                                    IMul EDx
                                    SAR EAx, 8  (* Div 256 *)
                                    Add EAx, EBx
                                   { If Temp > 32767 then Temp := 32767 }
                                    Cmp EAx, 32767
                                    JLE @Over1
                                    Mov EAx, 32767
                                    Jmp @Over2
                                    @Over1:
                                   { else If Temp < -32768 then Temp := -32768 }
                                    Cmp EAx, -32768
                                    JGE @Over2
                                    Mov EAx, -32768
                                    @Over2:
                                   { Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) }
                                    StoSW
                                   { Inc( My_Index ) }
                                    Add ESi, 2
                                    Inc ECx
                                    Jmp @Index_Loop
                                    @Out:
                                    PopAD
                                  End;
                                 {$EndIf}
                                 {$Else}
                                 {$IfDef Arm32}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR R0, My_Sample
                                    LdR R1, Remapped_Offset
                                    Add R0, R0, R1, LSL #1
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR R1, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    LdR R3, L_Channels
                                    LdR R4, Volume_Pointer
                                    Mov R2, #1
                                    Sub R4, R4, #1
                                    LdR R7, High_Value
                                    LdR R8, Low_Value
                                    .Loop1:
                                    Cmp R2, R3
                                    BGt .LOut
                                   (* Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                              Destination_Pointer^ *)
                                    LdRSH R5, [ R0 ], #2
                                    LdRB R6, [ R4, R2 ]
                                    Mul R5, R5, R6
                                    LdRSH R6, [ R1 ]
                                    Add R5, R6, R5, ASR #8
                                   (* If Temp > 32767 then Temp := 32767 *)
                                    Cmp R5, R7
                                    MovGt R5, R7
                                    BGE .LOver
                                   (* else If Temp < -32768 then Temp := -32768 *)
                                    Cmp R5, R8
                                    MovLt R5, R8
                                    .LOver:
                                   (* Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) *)
                                    StRH R5, [ R1 ], #2
                                   (* Inc( My_Index ) *)
                                    Add R2, R2, #1
                                    B .Loop1
                                    .LOut:
                                  End [ 'R0', 'R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8' ];
                                 {$Else}
                                 {$IfDef Arm64}
                                  Volume_Pointer := @Local_Volume;
                                  Asm
                                   (* My_Index := Remapped_Offset *)
                                    LdR X0, My_Sample
                                    LdRSW X1, Remapped_Offset
                                    Add X0, X0, X1, LSL #1
                                   (* Destination_Pointer := Work_Buffer *)
                                    LdR X1, Work_Buffer
                                   (* For Indexer := 1 to L_Channels do *)
                                    LdR W3, L_Channels
                                    LdR X4, Volume_Pointer
                                    Mov X2, #1
                                    Sub X4, X4, #1
                                    LdR W7, High_Value
                                    LdR W8, Low_Value
                                    .Loop1:
                                    Cmp X2, X3
                                    B.Gt .LOut
                                   (* Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                              Destination_Pointer^ *)
                                    LdRSH W5, [ X0 ], #2
                                    LdRB W9, [ X4, X2 ]
                                    LdRSH W6, [ X1 ]
                                    Mul W5, W5, W9
                                   {$IfDef HasBug}
                                    .Long 0x0B8520C5  (* Add W5,W6,W5,ASR #8 *)
                                   {$Else}
                                    Add W5, W6, W5, ASR #8
                                   {$EndIf}
                                   (* If Temp > 32767 then Temp := 32767 *)
                                    Cmp W5, W7
                                    CSel W5, W5, W7, LE
                                   (* If Temp < -32768 then Temp := -32768 *)
                                    Cmp W5, W8
                                    CSel W5, W5, W8, GE
                                   (* Destination_Pointer^ := Integer( Temp ); Inc( Destination_Pointer, 2 ) *)
                                    StRH W5, [ X1 ], #2
                                   (* Inc( My_Index ) *)
                                    Add X2, X2, #1
                                    B .Loop1
                                    .LOut:
                                  End [ 'X0', 'X1', 'X2', 'X3', 'X4', 'W5', 'W6', 'W7', 'W8', 'W9' ];
                                 {$Else}
                                  My_Index := Remapped_Offset;
                                  Destination_Pointer := Work_Buffer;
                                  For Indexer := 1 to L_Channels do
                                    Begin
                                      Temp := ( ( My_Sample^[ My_Index ] * Local_Volume[ Indexer ] ) div 256 ) +
                                              Destination_Pointer^;
                                      If Temp > 32767
                                        then
                                          Temp := 32767
                                        else
                                          If Temp < -32768
                                            then
                                              Temp := -32768;
                                      Destination_Pointer^ := Integer( Temp );
                                      Inc( My_Index );
                                      Inc( Destination_Pointer, 2 );
                                    End;
                                 {$EndIf} {Arm64}
                                 {$EndIf} {Arm32}
                                 {$EndIf} {Intel32}
                                 {$EndIf} {AMD64}
                                End;
                           {$Else}
                            VolumeMix16( My_Sample^[ Remapped_Offset ], Work_Buffer^,
                                         Sample_Size, Element.Volume^, L_Channels, Faster );
                           {$EndIf} {Optimize}
                          End;
                     {$IfDef Optimize}
                     {$IfDef AMD64}
                      Asm
                       { Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio }
                        MovSD Xmm0, Local_Sample_Offset
                        AddSD Xmm0, Local_Frequency_Ratio
                        MovSD Local_Sample_Offset, Xmm0
                        CvtSD2SI EAx, Xmm0
                       { Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels }
                        Mul L_Channels
                        Mov Remapped_Offset, EAx
                      End [ 'RAx', 'RDx', 'Xmm0' ];
                     {$Else}
                     {$IfDef Intel32}
                     {$IfDef SpeedPascal}
                      Asm
                        FLd Local_Sample_Offset
                        FLd Local_Frequency_Ratio
                        FAdd
                        FSt Local_Sample_Offset
                        FIStP Temp
                        Mov EAx, L_Channels
                        FWait
                        Mul dword ptr Temp
                        Mov Remapped_Offset, EAx
                      End;
                     {$Else}
                      Asm
                        Push EAx
                        Push EDx
                       { Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio }
                        FLd Local_Sample_Offset
                        FAdd Local_Frequency_Ratio
                        FSt Local_Sample_Offset
                        FIStP Temp
                       { Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels }
                        Mov EAx, L_Channels
                        FWait
                        Mul dword ptr Temp
                        Mov Remapped_Offset, EAx
                        Pop EDx
                        Pop EAx
                      End;
                     {$EndIf} {SP}
                     {$Else}
                     {$IfDef Arm32}
                     {$IfDef VFP}
                      Asm
                       (* Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio *)
                        FLdD D0, Local_Sample_Offset
                        FLdD D1, Local_Frequency_Ratio
                        FAddD D0, D0, D1
                        FStD D0, Local_Sample_Offset
                       (* Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels *)
                        FToSID S0, D0
                        LdR R0, L_Channels
                        FMRS R1, S0
                        Mul R0, R0, R1
                        StR R0, Remapped_Offset
                      End [ 'R0', 'R1', 'D0', 'D1' ];
                     {$Else}
                      Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio;
                      Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
                     {$EndIf} {VFP}
                     {$Else}
                     {$IfDef Arm64}
                      Asm
                       (* Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio *)
                        LdR D0, Local_Sample_Offset
                        LdR D1, Local_Frequency_Ratio
                        FAdd D0, D0, D1
                       (* Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels *)
                        LdR W0, L_Channels
                        StR D0, Local_Sample_Offset
                        FCvTZS W1, D0
                        Mul W0, W0, W1
                        StR W0, Remapped_Offset
                      End [ 'W0', 'W1', 'D0', 'D1' ];
                     {$Else}
                      Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio;
                      Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
                     {$EndIf} {Arm64}
                     {$EndIf} {Arm32}
                     {$EndIf} {Intel32}
                     {$EndIf} {AMD64}
                     {$Else}
                      Local_Sample_Offset := Local_Sample_Offset + Local_Frequency_Ratio;
                      Remapped_Offset := Trunc( Local_Sample_Offset ) * L_Channels;
                     {$EndIf} {Optimize}
                    End
                  else
                    If Element.Loop
                      then
                        Begin
                         { Restart the sound again }
                          Local_Sample_Offset := Float_Zero;
                          Remapped_Offset := 0;
                          Done := False;
                        End
                      else
                        If Stream = 0
                          then
                            Begin
                             { Fill the remaining buffer with silence and leave }
                              FillChar( Work_Buffer^, Work_Size, #0 );
                              Element.Status := Empty;
                              Inc( Stream );
                              Exit;
                            End;
              Until Done;
             {$IfDef Intel32}
              Work_Buffer := Pointer( LongWord( Work_Buffer ) + Sample_Size );
             {$Else}
              Work_Buffer := Work_Buffer + Sample_Size;
             {$EndIf}
              Work_Size := Work_Size - Sample_Size;
              Dec( Work_Samples );
            End;
          Inc( Stream );
          Element.Sample_Offset := Local_Sample_Offset;
         (* No tracing for sake of speed *)
        End;

      Var
        Indexer,
        My_Result,
        Mixing_Streams: LongInt;
      Begin
       (* No tracing for sake of speed *)
       { First determine how many streams are mixing }
        Mixing_Streams := 0;
        For Indexer := 0 to Max_Mixes do
          Case Mixer[ Indexer ].Status of
            Mixing:
              Inc( Mixing_Streams );
            Purging:
              Purge( Mixer[ Indexer ] );
          End; {case}
       { If no streams are mixing, simply fill the buffer with silence }
        If Mixing_Streams = 0
          then
            FillChar( Core_Buffer^, Buffer_Size, #0 )
          else
            Begin
             { Otherwise we have to do some mixing }
             {$IfDef MixSemaphore}
              My_Result := Request_Mutex_Semaphore( Global_Mix );
             {$EndIf}
              Stream := 0;
              For Indexer := 0 to Max_Mixes do
                Case Mixer[ Indexer ].Status of
                  Mixing:
                    If Mixer[ Indexer ].Frequency_Ratio = Float_Zero
                      then
                        Combiner( Mixer[ Indexer ] )
                      else
                        Frequency_Combiner( Mixer[ Indexer ], Channels );
                  Purging:
                    Purge( Mixer[ Indexer ] );
                End; {case}
             { We're done with the mixing }
             {$IfDef MixSemaphore}
              My_Result := Release_Mutex_Semaphore( Global_Mix );
             {$EndIf}
            End;
       (* No tracing for sake of speed *)
      End;

{----------------------------------------------------------------------------}
{$IfDef Temp_R_1} (* Turn Range checking back on if switched off *)
 {$R+}
{$EndIf}
{$IfDef Temp_Q_1} (* Turn Overflow checking back on if switched off *)
 {$Q+}
{$EndIf}
{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Resampler type - Start.

    This method starts the resampler
    object type.

***************************************)

    Constructor Resampler_Type.Start( Combine: Boolean );
      Const
        Title = 'Resampler_Type.Start';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Source_8Bit := Nil;
        Source_16Bit := Nil;
        Source_32Bit := Nil;
        Destination_8Bit := Nil;
        Destination_16Bit := Nil;
        Source_Size := 0;
        Destination_Size := 0;
        Source_Samples_Per_Second := 0;
        Destination_Samples_Per_Second := 0;
        Source_Channels := 0;
        Destination_Channels := 0;
        Source_Bits_Per_Channel := 0;
        Destination_Bits_Per_Channel := 0;
        Blend := Combine;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Destructor:  Resampler type - Finish.

    This method destroys the resampler
    object type.

***************************************)

    Destructor Resampler_Type.Finish;
      Const
        Title = 'Resampler_Type.Finish';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Source_8Bit := Nil;
        Source_16Bit := Nil;
        Source_32Bit := Nil;
        Destination_8Bit := Nil;
        Destination_16Bit := Nil;
        Source_Size := 0;
        Destination_Size := 0;
        Source_Samples_Per_Second := 0;
        Destination_Samples_Per_Second := 0;
        Source_Channels := 0;
        Destination_Channels := 0;
        Source_Bits_Per_Channel := 0;
        Destination_Bits_Per_Channel := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Resampler type - Set up source.

    This method sets up the source resampling
    parameters.  It returns an error code if the
    parameters are unsupported.

*************************************************)

    Function Resampler_Type.Set_Up_Source( Var Source; Size, Samples_Per_Second: LongWord;
                                           Channels, Bits_Per_Channel: Byte ): LongInt;
      Const
        Title = 'Resampler_Type.Set_Up_Source';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Our code doesn't support more than 8 source channels }
        If ( Channels < 1 ) or ( Channels > 8 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Invalid Channels!' );
             {$EndIf}
              Set_Up_Source := Invalid_Parameter;
              Exit;
            End;
        Source_8Bit := @Source;
        Source_16Bit := @Source;
        Source_32Bit := @Source;
        Source_Size := Size;
        Source_Samples_Per_Second := Samples_Per_Second;
        Source_Channels := Channels;
        Source_Bits_Per_Channel := Bits_Per_Channel;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Source_Size is ', Source_Size );
        TWriteLnInt( Trace_File, Title + ': Source_Channels is ', Source_Channels );
        TWriteLnInt( Trace_File, Title + ': Source_Bits_Per_Channel is', Source_Bits_Per_Channel );
       {$EndIf}
        Set_Up_Source := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Resampler type - Set up destination.

    This method sets up the destination resampling
    parameters.

*************************************************)

    Function Resampler_Type.Set_Up_Destination( Var Data: Resample_Record_Type ): LongInt;
      Const
        Title = 'Resampler_Type.Set_Up_Destination';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Our code doesn't support more than 8 destination channels }
        If ( Data.Channels < 1 ) or ( Data.Channels > 8 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid Channels!' );
             {$EndIf}
              Set_Up_Destination := Invalid_Parameter;
              Exit;
            End;
        Destination_8Bit := Pointer( Data.Samples );
        Destination_16Bit := Pointer( Data.Samples );
        Destination_Size := Data.Length;
        Destination_Samples_Per_Second := Data.Samples_Per_Second;
        Destination_Channels := Data.Channels;
        Destination_Bits_Per_Channel := Data.Bits_Per_Sample;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Destination_Size is ', Destination_Size );
        TWriteLnInt( Trace_File, Title + ': Destination_Channels is ', Destination_Channels );
        TWriteLnInt( Trace_File, Title + ': Destination_Bits_Per_Channel is', Destination_Bits_Per_Channel );
       {$EndIf}
        Set_Up_Destination := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Resampler type - Blend down 8.

    This method is called when the samples need
    to be blended into fewer channels.

*************************************************)

    Procedure Resampler_Type.Blend_Down8( Var Samples: Sample8_Bucket_Type );
      Const
        Title = 'Resampler_Type.Blend_Down8';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{Unfinished}
        If Source_Channels > 7
          then
            Begin
             { Blend channel 8 into surround channel }
              Samples[ 4 ] := byte( ( Samples[ 4 ] + Samples[ 8 ] ) shr 1 );
            End;
        If Destination_Channels = 7
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 7 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 6
          then
            Begin
             { Blend channel 7 into surround channel }
              Samples[ 4 ] := byte( ( Samples[ 4 ] + Samples[ 7 ] ) shr 1 );
            End;
        If Destination_Channels = 6
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 6 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 5
          then
            Begin
             { Blend channel 6 into surround channel }
              Samples[ 4 ] := byte( ( Samples[ 4 ] + Samples[ 6 ] ) shr 1 );
            End;
        If Destination_Channels = 5
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 5 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 4
          then
            Begin
             { Blend channel 5 into surround channel }
              Samples[ 4 ] := byte( ( Samples[ 4 ] + Samples[ 5 ] ) shr 1 );
            End;
        If Destination_Channels = 4
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 4 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 3
          then
            Begin
             { Blend channel 4 (Surround) into other channel }
              Samples[ 1 ] := byte( ( Samples[ 1 ] + Samples[ 4 ] ) shr 1 );
              Samples[ 2 ] := byte( ( Samples[ 2 ] + Samples[ 4 ] ) shr 1 );
              Samples[ 3 ] := byte( ( Samples[ 3 ] + Samples[ 4 ] ) shr 1 );
            End;
        If Destination_Channels = 3
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 3 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 2
          then
            Begin
             { Blend channel 3 (Center) into side channels }
              Samples[ 1 ] := byte( ( Samples[ 1 ] + Samples[ 3 ] ) shr 1 );
              Samples[ 2 ] := byte( ( Samples[ 2 ] + Samples[ 3 ] ) shr 1 );
            End;
        If Destination_Channels = 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 2 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 1
          then
            Begin
             { Blend channel 2 into channel 1 }
              Samples[ 1 ] := byte( ( Samples[ 1 ] + Samples[ 2 ] ) shr 1 );
            End;
{Unfinished}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished for a single channel!' );
       {$EndIf}
      End;

(*************************************************

  Procedure:  Resampler type - Blend down 16.

    This method is called when the samples need
    to be blended into fewer channels.

*************************************************)

    Procedure Resampler_Type.Blend_Down16( Var Samples: Sample16_Bucket_Type );
      Const
        Title = 'Resampler_Type.Blend_Down16';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{Unfinished}
        If Source_Channels > 7
          then
            Begin
             { Blend channel 8 into surround channel }
              Samples[ 4 ] := integer( ( Samples[ 4 ] + Samples[ 8 ] ) shr 1 );
            End;
        If Destination_Channels = 7
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 7 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 6
          then
            Begin
             { Blend channel 7 into surround channel }
              Samples[ 4 ] := integer( ( Samples[ 4 ] + Samples[ 7 ] ) shr 1 );
            End;
        If Destination_Channels = 6
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 6 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 5
          then
            Begin
             { Blend channel 6 into surround channel }
              Samples[ 4 ] := integer( ( Samples[ 4 ] + Samples[ 6 ] ) shr 1 );
            End;
        If Destination_Channels = 5
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 5 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 4
          then
            Begin
             { Blend channel 5 into surround channel }
              Samples[ 4 ] := integer( ( Samples[ 4 ] + Samples[ 5 ] ) shr 1 );
            End;
        If Destination_Channels = 4
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 4 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 3
          then
            Begin
             { Blend channel 4 (Surround) into other channel }
              Samples[ 1 ] := integer( ( Samples[ 1 ] + Samples[ 4 ] ) shr 1 );
              Samples[ 2 ] := integer( ( Samples[ 2 ] + Samples[ 4 ] ) shr 1 );
              Samples[ 3 ] := integer( ( Samples[ 3 ] + Samples[ 4 ] ) shr 1 );
            End;
        If Destination_Channels = 3
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 3 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 2
          then
            Begin
             { Blend channel 3 (Center) into side channels }
              Samples[ 1 ] := integer( ( Samples[ 1 ] + Samples[ 3 ] ) shr 1 );
              Samples[ 2 ] := integer( ( Samples[ 2 ] + Samples[ 3 ] ) shr 1 );
            End;
        If Destination_Channels = 2
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, finished for 2 channels!' );
             {$EndIf}
              Exit;
            End;
        If Source_Channels > 1
          then
            Begin
             { Blend channel 2 into channel 1 }
              Samples[ 1 ] := integer( ( Samples[ 1 ] + Samples[ 2 ] ) shr 1 );
            End;
{Unfinished}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished for a single channel!' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Resampler type - Resample 8 bit to 8 bit.

    This method resamples 8-bit source samples to 8-bit
    destination samples.

***********************************************************)

    Function Resampler_Type.Resample8to8: LongInt;
      Const
        Title = 'Resampler_Type.Resample8to8';
      Var
        Factor: Double;
        Indexer,
        Indexer1,
        Source_Sample,
        Destination_Index,
        Destination_Limit: LongWord;
        Temp,
        Last_Index,
        Source_Index,
        Source_Samples,
        Destination_Samples,
        Source_Channels_Local: LongInt;
        Shift_Amount: Integer;
        Samples: Sample8_Bucket_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Try
          Destination_Index := 0;
          Destination_Samples := Pred( Destination_Size div ( Destination_Channels * 1 ) );
          If Destination_Samples <= 0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, value too low!' );
               {$EndIf}
                Resample8to8 := Out_Of_Range;
                Exit;
              End;
          Destination_Limit := Pred( Destination_Size div 1 );
          Source_Channels_Local := Source_Channels;
          Source_Samples := Source_Size div ( Source_Channels_Local * 1 );
          Factor := Source_Samples / Destination_Samples;
          Shift_Amount := Destination_Bits_Per_Channel - Source_Bits_Per_Channel;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': Destination_Samples is', Destination_Samples );
          TWriteLnInt( Trace_File, Title + ': Destination_Limit is', Destination_Limit );
          TWriteLnInt( Trace_File, Title + ': Source_Samples is', Source_Samples );
          TWriteLnReal( Trace_File, Title + ': Factor is', Factor );
          TWriteLnInt( Trace_File, Title + ': Shift amount is', Shift_Amount );
          TWriteLn( Trace_File, Title + ': Calculations finished, starting sampling' );
         {$EndIf}
          Last_Index := -10;
          For Indexer := 0 to Destination_Samples do
            Begin
             { Calculate where to get the sample }
              Source_Sample := Trunc( Indexer * Factor );
              Source_Index := Source_Sample * Source_Channels_Local;
              If ( Source_Index < 0 ) or ( Source_Index > Source_Samples )
                then
                  Break;
             { See if we must get a new sampling }
              If Source_Index <> Last_Index
                then
                  Begin
                    Last_Index := Source_Index;
                   { Get the new samples }
                    For Indexer1 := 1 to Source_Channels_Local do
                      Begin
                        Temp := Source_8Bit^[ Source_Index ];
                        If Shift_Amount > 0
                          then
                            Temp := Temp shl Shift_Amount;
                        Samples[ Indexer1 ] := byte( Temp );
                        Inc( Source_Index );
                      End;
                   { Redistribute samples as needed }
                    If Blend and ( Source_Channels > Destination_Channels )
                      then
                        Blend_Down8( Samples )
                      else
                        Case Source_Channels_Local of
                          1:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovZX EAx, byte ptr Samples[1]
                                Mov byte ptr Samples[2], Al
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[3], Al
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[4], Al
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[5], Al
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[6], Al
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[7], Al
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[8], Al
                              End [ 'RAx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovZX EAx, byte ptr Samples[1]
                                Mov byte ptr Samples[2], Al
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[3], Al
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[4], Al
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[5], Al
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[6], Al
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[7], Al
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[8], Al
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 2 ] := Samples[ 1 ];
                              Samples[ 3 ] := Samples[ 1 ];
                              Samples[ 4 ] := Samples[ 1 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 1 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 1 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          2:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovZX EAx, byte ptr Samples[1]
                                MovZX EBx, byte ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov byte ptr Samples[5], Al
                               { Samples[6] := Samples[2] }
                                Mov byte ptr Samples[6], Bl
                               { Samples[7] := Samples[1] }
                                Mov byte ptr Samples[7], Al
                               { Samples[8] := Samples[2] }
                                Mov byte ptr Samples[8], Bl
                                Add Ax, Bx
                                SAR Ax, 1
                                Mov byte ptr Samples[3], Al
                               { Samples[4] := Samples[3] }
                                Mov byte ptr Samples[4], Al
                              End [ 'RAx', 'RBx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                                Push EBx
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovZX EAx, byte ptr Samples[1]
                                MovZX EBx, byte ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov byte ptr Samples[5], Al
                               { Samples[6] := Samples[2] }
                                Mov byte ptr Samples[6], Bl
                               { Samples[7] := Samples[1] }
                                Mov byte ptr Samples[7], Al
                               { Samples[8] := Samples[2] }
                                Mov byte ptr Samples[8], Bl
                                Add Ax, Bx
                                SAR Ax, 1
                                Mov byte ptr Samples[3], Al
                               { Samples[4] := Samples[3] }
                                Mov byte ptr Samples[4], Al
                                Pop EBx
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 3 ] := ( Samples[ 1 ] + Samples[ 2 ] ) shr 1;
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          3:
                            Begin
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          4:
                            Begin
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          5:
                            Begin
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          6:
                            Begin
                              Samples[ 7 ] := Samples[ 5 ];
                              Samples[ 8 ] := Samples[ 6 ];
                            End;
                          7:
                            Begin
                              Samples[ 8 ] := Samples[ 6 ];
                            End
                        End; {case}
                  End;
             { Write the destination samples }
              For Indexer1 := 1 to Destination_Channels do
                If Destination_Index < Destination_Limit
                  then
                    Begin
                      Destination_8Bit^[ Destination_Index ] := Samples[ Indexer1 ];
                      Inc( Destination_Index );
                    End;
            End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' exiting, Exception occured!' );
         {$EndIf}
          Resample8to8 := Exception_Occured;
          Exit;
        End; {try}
       { Set return code }
        Resample8to8 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Resampler type - Resample 16 bit to 8 bit.

    This method resamples 16-bit source samples to 8-bit
    destination samples.

***********************************************************)

    Function Resampler_Type.Resample16to8: LongInt;
      Const
        Title = 'Resampler_Type.Resample16to8';
      Var
        Factor: Double;
        Indexer,
        Indexer1,
        Source_Sample,
        Destination_Index,
        Destination_Limit: LongWord;
        Temp,
        Last_Index,
        Source_Index,
        Source_Samples,
        Destination_Samples,
        Source_Channels_Local: LongInt;
        Shift_Amount: Integer;
        Samples: Sample8_Bucket_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Try
          Destination_Index := 0;
          Destination_Samples := Pred( Destination_Size div ( Destination_Channels * 1 ) );
          If Destination_Samples <= 0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, value too low!' );
               {$EndIf}
                Resample16to8 := Out_Of_Range;
                Exit;
              End;
          Destination_Limit := Pred( Destination_Size div 1 );
          Source_Channels_Local := Source_Channels;
          Source_Samples := Source_Size div ( Source_Channels_Local * 2 );
          Factor := Source_Samples / Destination_Samples;
          Shift_Amount := Source_Bits_Per_Channel - Destination_Bits_Per_Channel;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': Destination_Samples is', Destination_Samples );
          TWriteLnInt( Trace_File, Title + ': Destination_Limit is', Destination_Limit );
          TWriteLnInt( Trace_File, Title + ': Source_Samples is', Source_Samples );
          TWriteLnReal( Trace_File, Title + ': Factor is', Factor );
          TWriteLnInt( Trace_File, Title + ': Shift amount is', Shift_Amount );
          TWriteLn( Trace_File, Title + ': Calculations finished, starting sampling' );
         {$EndIf}
          Last_Index := -10;
          For Indexer := 0 to Destination_Samples do
            Begin
             { Calculate where to get the sample }
              Source_Sample := Trunc( Indexer * Factor );
              Source_Index := Source_Sample * Source_Channels_Local;
              If ( Source_Index < 0 ) or ( Source_Index > Source_Samples )
                then
                  Break;
             { See if we must get a new sampling }
              If Source_Index <> Last_Index
                then
                  Begin
                    Last_Index := Source_Index;
                   { Get new samples }
                    For Indexer1 := 1 to Source_Channels_Local do
                      Begin
                        Temp := Source_16Bit^[ Source_Index ];
                        If Shift_Amount > 0
                          then
                            Temp := ( Temp shr Shift_Amount ) + $80;
                        Samples[ Indexer1 ] := byte( Temp );
                        Inc( Source_Index );
                      End;
                   { Redistribute samples as needed }
                    If Blend and ( Source_Channels > Destination_Channels )
                      then
                        Blend_Down8( Samples )
                      else
                        Case Source_Channels_Local of
                          1:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovZX EAx, byte ptr Samples[1]
                                Mov byte ptr Samples[2], Al
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[3], Al
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[4], Al
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[5], Al
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[6], Al
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[7], Al
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[8], Al
                              End [ 'RAx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovZX EAx, byte ptr Samples[1]
                                Mov byte ptr Samples[2], Al
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[3], Al
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[4], Al
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[5], Al
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[6], Al
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[7], Al
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[8], Al
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 2 ] := Samples[ 1 ];
                              Samples[ 3 ] := Samples[ 1 ];
                              Samples[ 4 ] := Samples[ 1 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 1 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 1 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          2:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovZX EAx, byte ptr Samples[1]
                                MovZX EBx, byte ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov byte ptr Samples[5], Al
                               { Samples[6] := Samples[2] }
                                Mov byte ptr Samples[6], Bl
                               { Samples[7] := Samples[1] }
                                Mov byte ptr Samples[7], Al
                               { Samples[8] := Samples[2] }
                                Mov byte ptr Samples[8], Bl
                                Add Ax, Bx
                                SAR Ax, 1
                                Mov byte ptr Samples[3], Al
                               { Samples[4] := Samples[3] }
                                Mov byte ptr Samples[4], Al
                              End [ 'RAx', 'RBx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                                Push EBx
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovZX EAx, byte ptr Samples[1]
                                MovZX EBx, byte ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov byte ptr Samples[5], Al
                               { Samples[6] := Samples[2] }
                                Mov byte ptr Samples[6], Bl
                               { Samples[7] := Samples[1] }
                                Mov byte ptr Samples[7], Al
                               { Samples[8] := Samples[2] }
                                Mov byte ptr Samples[8], Bl
                                Add Ax, Bx
                                SAR Ax, 1
                                Mov byte ptr Samples[3], Al
                               { Samples[4] := Samples[3] }
                                Mov byte ptr Samples[4], Al
                                Pop EBx
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 3 ] := ( Samples[ 1 ] + Samples[ 2 ] ) shr 1;
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          3:
                            Begin
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          4:
                            Begin
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          5:
                            Begin
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          6:
                            Begin
                              Samples[ 7 ] := Samples[ 5 ];
                              Samples[ 8 ] := Samples[ 6 ];
                            End;
                          7:
                            Begin
                              Samples[ 8 ] := Samples[ 6 ];
                            End
                        End; {case}
                  End;
             { Write the destination samples }
              For Indexer1 := 1 to Destination_Channels do
                If Destination_Index < Destination_Limit
                  then
                    Begin
                      Destination_8Bit^[ Destination_Index ] := Samples[ Indexer1 ];
                      Inc( Destination_Index );
                    End;
            End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' exiting, Exception occured!' );
         {$EndIf}
          Resample16to8 := Exception_Occured;
          Exit
        End; {try}
       { Set the return code }
        Resample16to8 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Resampler type - Resample 32 bit to 8 bit.

    This method resamples 32-bit source samples to 8-bit
    destination samples.

***********************************************************)

    Function Resampler_Type.Resample32to8: LongInt;
      Const
        Title = 'Resampler_Type.Resample32to8';
      Var
        Factor: Double;
        Indexer,
        Indexer1,
        Source_Sample,
        Destination_Index,
        Destination_Limit: LongWord;
        Temp,
        Last_Index,
        Source_Index,
        Source_Samples,
        Destination_Samples,
        Source_Channels_Local: LongInt;
        Shift_Amount: Integer;
        Samples: Sample8_Bucket_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
Write( 'SoundBse-c ' );
        Try
          Destination_Index := 0;
          Destination_Samples := Pred( Destination_Size div ( Destination_Channels * 1 ) );
          If Destination_Samples <= 0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, value too low!' );
               {$EndIf}
                Resample32to8 := Out_Of_Range;
                Exit;
              End;
          Destination_Limit := Pred( Destination_Size div 1 );
          Source_Channels_Local := Source_Channels;
          Source_Samples := Source_Size div ( Source_Channels_Local * 4 );
          Factor := Source_Samples / Destination_Samples;
          Shift_Amount := Source_Bits_Per_Channel - Destination_Bits_Per_Channel;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': Destination_Samples is', Destination_Samples );
          TWriteLnInt( Trace_File, Title + ': Destination_Limit is', Destination_Limit );
          TWriteLnInt( Trace_File, Title + ': Source_Samples is', Source_Samples );
          TWriteLnReal( Trace_File, Title + ': Factor is', Factor );
          TWriteLnInt( Trace_File, Title + ': Shift amount is', Shift_Amount );
          TWriteLn( Trace_File, Title + ': Calculations finished, starting sampling' );
         {$EndIf}
          Last_Index := -10;
          For Indexer := 0 to Destination_Samples do
            Begin
             { Calculate where to get the sample }
              Source_Sample := Trunc( Indexer * Factor );
              Source_Index := Source_Sample * Source_Channels_Local;
              If ( Source_Index < 0 ) or ( Source_Index > Source_Samples )
                then
                  Break;
             { See if we can repeat the last sampling }
              If Source_Index <> Last_Index
                then
                  Begin
                    Last_Index := Source_Index;
                   { Get new samples }
                    For Indexer1 := 1 to Source_Channels_Local do
                      Begin
                        Temp := Source_32Bit^[ Source_Index ];
                        If Shift_Amount > 0
                          then
                            Temp := ( Temp shr Shift_Amount ) + $80;
                        Samples[ Indexer1 ] := byte( Temp );
                        Inc( Source_Index );
                      End;
                   { Redistribute samples as needed }
                    If Blend and ( Source_Channels > Destination_Channels )
                      then
                        Blend_Down8( Samples )
                      else
                        Case Source_Channels_Local of
                          1:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovZX EAx, byte ptr Samples[1]
                                Mov byte ptr Samples[2], Al
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[3], Al
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[4], Al
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[5], Al
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[6], Al
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[7], Al
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[8], Al
                              End [ 'RAx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovZX EAx, byte ptr Samples[1]
                                Mov byte ptr Samples[2], Al
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[3], Al
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[4], Al
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[5], Al
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[6], Al
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[7], Al
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov byte ptr Samples[8], Al
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 2 ] := Samples[ 1 ];
                              Samples[ 3 ] := Samples[ 1 ];
                              Samples[ 4 ] := Samples[ 1 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 1 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 1 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          2:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovZX EAx, byte ptr Samples[1]
                                MovZX EBx, byte ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov byte ptr Samples[5], Al
                               { Samples[6] := Samples[2] }
                                Mov byte ptr Samples[6], Bl
                               { Samples[7] := Samples[1] }
                                Mov byte ptr Samples[7], Al
                               { Samples[8] := Samples[2] }
                                Mov byte ptr Samples[8], Bl
                                Add Ax, Bx
                                SAR Ax, 1
                                Mov byte ptr Samples[3], Al
                               { Samples[4] := Samples[3] }
                                Mov byte ptr Samples[4], Al
                              End [ 'RAx', 'RBx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                                Push EBx
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovZX EAx, byte ptr Samples[1]
                                MovZX EBx, byte ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov byte ptr Samples[5], Al
                               { Samples[6] := Samples[2] }
                                Mov byte ptr Samples[6], Bl
                               { Samples[7] := Samples[1] }
                                Mov byte ptr Samples[7], Al
                               { Samples[8] := Samples[2] }
                                Mov byte ptr Samples[8], Bl
                                Add Ax, Bx
                                SAR Ax, 1
                                Mov byte ptr Samples[3], Al
                               { Samples[4] := Samples[3] }
                                Mov byte ptr Samples[4], Al
                                Pop EBx
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 3 ] := ( Samples[ 1 ] + Samples[ 2 ] ) shr 1;
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          3:
                            Begin
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          4:
                            Begin
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          5:
                            Begin
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          6:
                            Begin
                              Samples[ 7 ] := Samples[ 5 ];
                              Samples[ 8 ] := Samples[ 6 ];
                            End;
                          7:
                            Begin
                              Samples[ 8 ] := Samples[ 6 ];
                            End
                        End; {case}
                  End;
             { Write the destination samples }
              For Indexer1 := 1 to Destination_Channels do
                If Destination_Index < Destination_Limit
                  then
                    Begin
                      Destination_8Bit^[ Destination_Index ] := Samples[ Indexer1 ];
                      Inc( Destination_Index );
                    End;
            End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' exiting, Exception occured!' );
         {$EndIf}
          Resample32to8 := Exception_Occured;
          Exit;
        End; {try}
       { Set return code }
        Resample32to8 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Resampler type - Resample 8 bit to 16 bit.

    This method resamples 8-bit source samples to 16-bit
    destination samples.

***********************************************************)

    Function Resampler_Type.Resample8to16: LongInt;
      Const
        Title = 'Resampler_Type.Resample8to16';
      Var
        Factor: Double;
        Indexer,
        Indexer1,
        Source_Sample,
        Destination_Index,
        Destination_Limit: LongWord;
        Temp,
        Last_Index,
        Source_Index,
        Source_Samples,
        Destination_Samples,
        Source_Channels_Local: LongInt;
        Samples: Sample16_Bucket_Type;
        Shift_Amount: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Try
          Destination_Index := 0;
          Destination_Samples := Pred( Destination_Size div ( Destination_Channels * 2 ) );
          If Destination_Samples <= 0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, value too low!' );
               {$EndIf}
                Resample8to16 := Out_Of_Range;
                Exit;
              End;
          Destination_Limit := Pred( Destination_Size div 2 );
          Source_Channels_Local := Source_Channels;
          Source_Samples := Source_Size div Source_Channels_Local;
          Factor := Source_Samples / Destination_Samples;
          Shift_Amount := Destination_Bits_Per_Channel - Source_Bits_Per_Channel;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': Destination_Samples is', Destination_Samples );
          TWriteLnInt( Trace_File, Title + ': Destination_Limit is', Destination_Limit );
          TWriteLnInt( Trace_File, Title + ': Source_Samples is', Source_Samples );
          TWriteLnReal( Trace_File, Title + ': Factor is', Factor );
          TWriteLnInt( Trace_File, Title + ': Shift amount is', Shift_Amount );
          TWriteLn( Trace_File, Title + ': Calculations finished, starting sampling' );
         {$EndIf}
          Last_Index := -10;
          For Indexer := 0 to Destination_Samples do
            Begin
             { Calculate where to get the sample }
              Source_Sample := Trunc( Indexer * Factor );
              Source_Index := Source_Sample * Source_Channels_Local;
              If ( Source_Index < 0 ) or ( Source_Index > Source_Samples )
                then
                  Break;
             { See if we can repeat the last sampling }
              If Source_Index <> Last_Index
                then
                  Begin
                    Last_Index := Source_Index;
                   { Get new samples }
                    For Indexer1 := 1 to Source_Channels_Local do
                      Begin
                        Temp := Source_8Bit^[ Source_Index ];
                        Samples[ Indexer1 ] := integer( ( Temp - 128 ) shl Shift_Amount );
                        Inc( Source_Index );
                      End;
                   { Redistribute samples as needed }
                    If Blend and ( Source_Channels > Destination_Channels )
                      then
                        Blend_Down16( Samples )
                      else
                        Case Source_Channels_Local of
                          1:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovSX EAx, word ptr Samples[1]
                                Mov word ptr Samples[2], Ax
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov word ptr Samples[3], Ax
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov word ptr Samples[4], Ax
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov word ptr Samples[5], Ax
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov word ptr Samples[6], Ax
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov word ptr Samples[7], Ax
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov word ptr Samples[8], Ax
                              End [ 'RAx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovSX EAx, word ptr Samples[1]
                                Mov word ptr Samples[2], Ax
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov word ptr Samples[3], Ax
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov word ptr Samples[4], Ax
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov word ptr Samples[5], Ax
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov word ptr Samples[6], Ax
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov word ptr Samples[7], Ax
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov word ptr Samples[8], Ax
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 2 ] := Samples[ 1 ];
                              Samples[ 3 ] := Samples[ 1 ];
                              Samples[ 4 ] := Samples[ 1 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 1 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 1 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          2:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovSX EAx, word ptr Samples[1]
                                MovSX EBx, word ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov word ptr Samples[5], Ax
                               { Samples[6] := Samples[2] }
                                Mov word ptr Samples[6], Bx
                               { Samples[7] := Samples[1] }
                                Mov word ptr Samples[7], Ax
                               { Samples[8] := Samples[2] }
                                Mov word ptr Samples[8], Bx
                                Add EAx, EBx
                                SAR EAx, 1
                                Mov word ptr Samples[3], Ax
                               { Samples[4] := Samples[3] }
                                Mov word ptr Samples[4], Ax
                              End [ 'RAx', 'RBx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                                Push EBx
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovSX EAx, word ptr Samples[1]
                                MovSX EBx, word ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov word ptr Samples[5], Ax
                               { Samples[6] := Samples[2] }
                                Mov word ptr Samples[6], Bx
                               { Samples[7] := Samples[1] }
                                Mov word ptr Samples[7], Ax
                               { Samples[8] := Samples[2] }
                                Mov word ptr Samples[8], Bx
                                Add EAx, EBx
                                SAR EAx, 1
                                Mov word ptr Samples[3], Ax
                               { Samples[4] := Samples[3] }
                                Mov word ptr Samples[4], Ax
                                Pop EBx
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 3 ] := ( Samples[ 1 ] + Samples[ 2 ] ) shr 1;
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          3:
                            Begin
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          4:
                            Begin
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          5:
                            Begin
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          6:
                            Begin
                              Samples[ 7 ] := Samples[ 5 ];
                              Samples[ 8 ] := Samples[ 6 ];
                            End;
                          7:
                            Begin
                              Samples[ 8 ] := Samples[ 6 ];
                            End
                        End; {case}
                  End;
             { Write the destination samples }
              For Indexer1 := 1 to Destination_Channels do
                If Destination_Index < Destination_Limit
                  then
                    Begin
                      Destination_16Bit^[ Destination_Index ] := Samples[ Indexer1 ];
                      Inc( Destination_Index );
                    End;
            End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' exiting, Exception occured!' );
         {$EndIf}
          Resample8to16 := Exception_Occured;
          Exit;
        End; {try}
       { Set the return code }
        Resample8to16 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Resampler type - Resample 16 bit to 16 bit.

    This method resamples 16-bit source samples to 16-bit
    destination samples.

***********************************************************)

    Function Resampler_Type.Resample16to16: LongInt;
      Const
        Title = 'Resampler_Type.Resample16to16';
      Var
        Factor: Double;
        Indexer,
        Indexer1,
        Source_Sample,
        Destination_Index,
        Destination_Limit: LongWord;
        Temp,
        Last_Index,
        Source_Index,
        Source_Samples,
        Destination_Samples,
        Source_Channels_Local: LongInt;
        Samples: Sample16_Bucket_Type;
        Shift_Amount: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Try
          Destination_Index := 0;
          Destination_Samples := Pred( Destination_Size div ( Destination_Channels * 2 ) );
          If Destination_Samples <= 0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, value too low!' );
               {$EndIf}
                Resample16to16 := Out_Of_Range;
                Exit;
              End;
          Destination_Limit := Pred( Destination_Size div 2 );
          Source_Channels_Local := Source_Channels;
          Source_Samples := Source_Size div ( Source_Channels_Local * 2 );
          Factor := Source_Samples / Destination_Samples;
          Shift_Amount := Destination_Bits_Per_Channel - Source_Bits_Per_Channel;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': Destination_Samples is', Destination_Samples );
          TWriteLnInt( Trace_File, Title + ': Destination_Limit is', Destination_Limit );
          TWriteLnInt( Trace_File, Title + ': Source_Samples is', Source_Samples );
          TWriteLnReal( Trace_File, Title + ': Factor is', Factor );
          TWriteLnInt( Trace_File, Title + ': Shift amount is', Shift_Amount );
          TWriteLn( Trace_File, Title + ': Calculations finished, starting sampling' );
         {$EndIf}
          Last_Index := -10;
          For Indexer := 0 to Destination_Samples do
            Begin
             { Calculate where to get the sample }
              Source_Sample := Trunc( Indexer * Factor );
              Source_Index := Source_Sample * Source_Channels_Local;
              If ( Source_Index < 0 ) or ( Source_Index > Source_Samples )
                then
                  Break;
             { See if we can repeat the last sampling }
              If Source_Index <> Last_Index
                then
                  Begin
                    Last_Index := Source_Index;
                   { Get new samples }
                    For Indexer1 := 1 to Source_Channels_Local do
                      Begin
                        Temp := Source_16Bit^[ Source_Index ];
                        If Shift_Amount > 0
                          then
                            Temp := integer( Temp shl Shift_Amount );
                        Samples[ Indexer1 ] := integer( Temp );
                        Inc( Source_Index );
                      End;
                   { Redistribute samples as needed }
                    If Blend and ( Source_Channels > Destination_Channels )
                      then
                        Blend_Down16( Samples )
                      else
                        Case Source_Channels_Local of
                          1:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovSX EAx, word ptr Samples[1]
                                Mov word ptr Samples[2], Ax
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov word ptr Samples[3], Ax
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov word ptr Samples[4], Ax
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov word ptr Samples[5], Ax
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov word ptr Samples[6], Ax
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov word ptr Samples[7], Ax
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov word ptr Samples[8], Ax
                              End [ 'RAx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovSX EAx, word ptr Samples[1]
                                Mov word ptr Samples[2], Ax
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov word ptr Samples[3], Ax
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov word ptr Samples[4], Ax
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov word ptr Samples[5], Ax
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov word ptr Samples[6], Ax
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov word ptr Samples[7], Ax
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov word ptr Samples[8], Ax
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 2 ] := Samples[ 1 ];
                              Samples[ 3 ] := Samples[ 1 ];
                              Samples[ 4 ] := Samples[ 1 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 1 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 1 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          2:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovSX EAx, word ptr Samples[1]
                                MovSX EBx, word ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov word ptr Samples[5], Ax
                               { Samples[6] := Samples[2] }
                                Mov word ptr Samples[6], Bx
                               { Samples[7] := Samples[1] }
                                Mov word ptr Samples[7], Ax
                               { Samples[8] := Samples[2] }
                                Mov word ptr Samples[8], Bx
                                Add EAx, EBx
                                SAR EAx, 1
                                Mov word ptr Samples[3], Ax
                               { Samples[4] := Samples[3] }
                                Mov word ptr Samples[4], Ax
                              End [ 'RAx', 'RBx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                                Push EBx
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovSX EAx, word ptr Samples[1]
                                MovSX EBx, word ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov word ptr Samples[5], Ax
                               { Samples[6] := Samples[2] }
                                Mov word ptr Samples[6], Bx
                               { Samples[7] := Samples[1] }
                                Mov word ptr Samples[7], Ax
                               { Samples[8] := Samples[2] }
                                Mov word ptr Samples[8], Bx
                                Add EAx, EBx
                                SAR EAx, 1
                                Mov word ptr Samples[3], Ax
                               { Samples[4] := Samples[3] }
                                Mov word ptr Samples[4], Ax
                                Pop EBx
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 3 ] := ( Samples[ 1 ] + Samples[ 2 ] ) shr 1;
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          3:
                            Begin
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          4:
                            Begin
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          5:
                            Begin
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          6:
                            Begin
                              Samples[ 7 ] := Samples[ 5 ];
                              Samples[ 8 ] := Samples[ 6 ];
                            End;
                          7:
                            Begin
                              Samples[ 8 ] := Samples[ 6 ];
                            End
                        End; {case}
                  End;
             { Write the destination samples }
              For Indexer1 := 1 to Destination_Channels do
                If Destination_Index < Destination_Limit
                  then
                    Begin
                      Destination_16Bit^[ Destination_Index ] := Samples[ Indexer1 ];
                      Inc( Destination_Index );
                    End;
            End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' exiting, Exception occured!' );
         {$EndIf}
          Resample16to16 := Exception_Occured;
          Exit;
        End; {try}
       { Set the return code }
        Resample16to16 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***********************************************************

  Function:  Resampler type - Resample 32 bit to 16 bit.

    This method resamples 32-bit source samples to 16-bit
    destination samples.

***********************************************************)

    Function Resampler_Type.Resample32to16: LongInt;
      Const
        Title = 'Resampler_Type.Resample32to16';
      Var
        Factor: Double;
        Indexer,
        Indexer1,
        Source_Sample,
        Destination_Index,
        Destination_Limit: LongWord;
        Temp,
        Last_Index,
        Source_Index,
        Source_Samples,
        Destination_Samples,
        Source_Channels_Local: LongInt;
        Samples: Sample16_Bucket_Type;
        Shift_Amount: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
Write( 'SoundBse-f ' );
        Try
          Destination_Index := 0;
          Destination_Samples := Pred( Destination_Size div ( Destination_Channels * 2 ) );
          If Destination_Samples <= 0
            then
              Begin
               {$IfDef Trace}
                TWriteLn( Trace_File, Title + ' exiting, value too low!' );
               {$EndIf}
                Resample32to16 := Out_Of_Range;
                Exit;
              End;
          Destination_Limit := Pred( Destination_Size div 2 );
          Source_Channels_Local := Source_Channels;
          Source_Samples := Source_Size div ( Source_Channels_Local * 4 );
          Factor := Source_Samples / Destination_Samples;
          Shift_Amount := Source_Bits_Per_Channel - Destination_Bits_Per_Channel;
         {$IfDef Trace}
          TWriteLnInt( Trace_File, Title + ': Destination_Samples is', Destination_Samples );
          TWriteLnInt( Trace_File, Title + ': Destination_Limit is', Destination_Limit );
          TWriteLnInt( Trace_File, Title + ': Source_Samples is', Source_Samples );
          TWriteLnReal( Trace_File, Title + ': Factor is', Factor );
          TWriteLnInt( Trace_File, Title + ': Shift amount is', Shift_Amount );
          TWriteLn( Trace_File, Title + ': Calculations finished, starting sampling' );
         {$EndIf}
          Last_Index := -10;
          For Indexer := 0 to Destination_Samples do
            Begin
             { Calculate where to get the sample }
              Source_Sample := Trunc( Indexer * Factor );
              Source_Index := Source_Sample * Source_Channels_Local;
              If ( Source_Index < 0 ) or ( Source_Index > Source_Samples )
                then
                  Break;
             { See if we can repeat the last sampling }
              If Source_Index <> Last_Index
                then
                  Begin
                    Last_Index := Source_Index;
                   { Get new samples }
                    For Indexer1 := 1 to Source_Channels_Local do
                      Begin
                        Temp := Source_32Bit^[ Source_Index ];
                        If Shift_Amount > 0
                          then
                            Temp := integer( Temp shr Shift_Amount );
                        Samples[ Indexer1 ] := integer( Temp );
                        Inc( Source_Index );
                      End;
                   { Redistribute samples as needed }
                    If Blend and ( Source_Channels > Destination_Channels )
                      then
                        Blend_Down16( Samples )
                      else
                        Case Source_Channels_Local of
                          1:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovSX EAx, word ptr Samples[1]
                                Mov word ptr Samples[2], Ax
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov word ptr Samples[3], Ax
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov word ptr Samples[4], Ax
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov word ptr Samples[5], Ax
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov word ptr Samples[6], Ax
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov word ptr Samples[7], Ax
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov word ptr Samples[8], Ax
                              End [ 'RAx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                               { Samples[ 2 ] := Samples[ 1 ] }
                                MovSX EAx, word ptr Samples[1]
                                Mov word ptr Samples[2], Ax
                               { Samples[ 3 ] := Samples[ 1 ] }
                                Mov word ptr Samples[3], Ax
                               { Samples[ 4 ] := Samples[ 1 ] }
                                Mov word ptr Samples[4], Ax
                               { Samples[ 5 ] := Samples[ 1 ] }
                                Mov word ptr Samples[5], Ax
                               { Samples[ 6 ] := Samples[ 1 ] }
                                Mov word ptr Samples[6], Ax
                               { Samples[ 7 ] := Samples[ 1 ] }
                                Mov word ptr Samples[7], Ax
                               { Samples[ 8 ] := Samples[ 1 ] }
                                Mov word ptr Samples[8], Ax
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 2 ] := Samples[ 1 ];
                              Samples[ 3 ] := Samples[ 1 ];
                              Samples[ 4 ] := Samples[ 1 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 1 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 1 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          2:
                            Begin
                             {$IfDef AMD64}
                              Asm
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovSX EAx, word ptr Samples[1]
                                MovSX EBx, word ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov word ptr Samples[5], Ax
                               { Samples[6] := Samples[2] }
                                Mov word ptr Samples[6], Bx
                               { Samples[7] := Samples[1] }
                                Mov word ptr Samples[7], Ax
                               { Samples[8] := Samples[2] }
                                Mov word ptr Samples[8], Bx
                                Add EAx, EBx
                                SAR EAx, 1
                                Mov word ptr Samples[3], Ax
                               { Samples[4] := Samples[3] }
                                Mov word ptr Samples[4], Ax
                              End [ 'RAx', 'RBx' ];
                             {$Else}
                             {$IfDef Intel32}
                              Asm
                                Push EAx
                                Push EBx
                               { Samples[3] := ( Samples[1] + Samples[2] ) shr 1 }
                                MovSX EAx, word ptr Samples[1]
                                MovSX EBx, word ptr Samples[2]
                               { Samples[5] := Samples[1] }
                                Mov word ptr Samples[5], Ax
                               { Samples[6] := Samples[2] }
                                Mov word ptr Samples[6], Bx
                               { Samples[7] := Samples[1] }
                                Mov word ptr Samples[7], Ax
                               { Samples[8] := Samples[2] }
                                Mov word ptr Samples[8], Bx
                                Add EAx, EBx
                                SAR EAx, 1
                                Mov word ptr Samples[3], Ax
                               { Samples[4] := Samples[3] }
                                Mov word ptr Samples[4], Ax
                                Pop EBx
                                Pop EAx
                              End;
                             {$Else}
                              Samples[ 3 ] := ( Samples[ 1 ] + Samples[ 2 ] ) shr 1;
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                             {$EndIf} {Intel32}
                             {$EndIf} {AMD64}
                            End;
                          3:
                            Begin
                              Samples[ 4 ] := Samples[ 3 ];
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          4:
                            Begin
                              Samples[ 5 ] := Samples[ 1 ];
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          5:
                            Begin
                              Samples[ 6 ] := Samples[ 2 ];
                              Samples[ 7 ] := Samples[ 1 ];
                              Samples[ 8 ] := Samples[ 2 ];
                            End;
                          6:
                            Begin
                              Samples[ 7 ] := Samples[ 5 ];
                              Samples[ 8 ] := Samples[ 6 ];
                            End;
                          7:
                            Begin
                              Samples[ 8 ] := Samples[ 6 ];
                            End
                        End; {case}
                  End;
             { Write the destination samples }
              For Indexer1 := 1 to Destination_Channels do
                If Destination_Index < Destination_Limit
                  then
                    Begin
                      Destination_16Bit^[ Destination_Index ] := Samples[ Indexer1 ];
                      Inc( Destination_Index );
                    End;
            End;
        Except
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' exiting, Exception occured!' );
         {$EndIf}
          Resample32to16 := Exception_Occured;
        End; {try}
       { Set return code }
        Resample32to16 := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(***************************************

  Function:  Resampler type - Resample.

    This function attempts to resample
    the source sound into the format of
    the destination buffer.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Resampler_Type.Resample: LongInt;
      Const
        Title = 'Resampler_Type.Resample';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return value }
        My_Result := 0;
       { Determine which type of resampling to do }
        Case Destination_Bits_Per_Channel of
          1..8:
            Case Source_Bits_Per_Channel of
              1..8:
                My_Result := Resample8to8;
              9..16:
                My_Result := Resample16to8;
              17..32:
                My_Result := Resample32to8;
              else
                My_Result := Invalid_Parameter;
            End; {case}
          9..16:
            Case Source_Bits_Per_Channel of
              1..8:
                My_Result := Resample8to16;
              9..16:
                My_Result := Resample16to16;
              17..32:
                My_Result := Resample32to16;
              else
                My_Result := Invalid_Parameter;
            End; {case}
          else
            My_Result := Invalid_Parameter;
        End; {case}
       { Set the return code }
        Resample := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Clamp.

    This bprocedure clamps the given
    value to between 0.0 and 1.0.

***************************************)

    Procedure Clamp( Var Value: My_Real_Type );
     {$IfDef FreePascal} Inline; {$EndIf}
     {$IfDef VirtualPascal} Inline; {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Clamp starting' );
       {$EndIf}
        If Value < Float_Zero
          then
            Value := Float_Zero
          else
            If Value > 1.0
              then
                Value := 1.0;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Clamp finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Constructor:  Primary Buffer Type - Start.

    This method sets up the Primary buffer
    structure for use.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Constructor Primary_Buffer_Type.Start( Var My_Result: LongInt );
      Const
        Title = 'Primary_Buffer_Type.Start';
      Var
        Indexer: LongWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the return variable }
        My_Result := 0;
       { Initialize the structure }
        Semaphore_Object_Type.Initialize( My_Result );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Initialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Initialize error', My_Result );
             {$EndIf}
              Exit;
            End;
       { Initialize internal variables }
        ID := Identity;
        Current_Channels := 0;
        Current_Bits_Per_Sample := 0;
        Current_Samples_Per_Second := 0;
       { Initialize the mix structure }
        For Indexer := 0 to Max_Mixes do
          With Mixer[ Indexer ] do
            Begin
              Status := Empty;
              Loop := False;
              Where := Nil;
              Buffer := Nil;
              Size := 0;
              Amount_Left := 0;
              Volume := Nil;
              Frequency_Ratio := Float_Zero;
              Sample_Offset := Float_Zero;
              Originator := Nil;
            End;
       { Initialize the listener structure }
        Listener_Data.Position := Zero_Vector;
        Listener_Data.Velocity := Zero_Vector;
        Listener_Data.Doppler_Factor := 1.0;
        Listener_Data.Distance_Factor := 1.0;
        Listener_Data.Roll_Off_Factor := 1.0;
        Listener_Data.Orientation_Top := Upward_Vector;
        Listener_Data.Orientation_Front := Forward_Vector;
        Listener_Data.Sound_Velocity_In_Medium := 343.22;
        Listener_Data.Sound_Medium := Air;
        Listener_Data.Temperature := 20;
        Normalize( Listener_Data.Orientation_Top );
        Normalize( Listener_Data.Orientation_Front );
        Listener_Data.Distance_Calculation := Default_Distance_Calculation;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Destructor:  Primary Buffer Type - Finish.

    This method closes down the Primary buffer
    structure.

*************************************************)

    Destructor Primary_Buffer_Type.Finish;
      Const
        Title = 'Primary_Buffer_Type.Finish';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Uninitialize error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Uninitialize error', My_Result );
             {$EndIf}
            End;
        Inc( ID );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Primary Buffer Type - Create Buffer.

    This method creates a sound buffer.  It
    returns zero if successful, otherwise an error
    code.

*************************************************)

    Function Primary_Buffer_Type.CreateBuffer( Var Sound: Buffer2_Type ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.CreateBuffer';
      Var
        My_Result: LongInt;
        Total_Samples: LongWord;
        Ratio: Single;
        Resampler: Resampler_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + ':  Channels:', Sound.Channels );
        TWriteLnInt( Trace_File, Title + ':  Bits Per Sample:', Sound.Bits_Per_Sample );
        TWriteLnInt( Trace_File, Title + ':  Samples Per Second:', Sound.Samples_Per_Second );
       {$EndIf}
       { Initialize the result variable }
        My_Result := 0;
       { Exit if buffer parameters are not logical }
        If ( Sound.Bits_Per_Sample < 2 ) or ( Sound.Channels < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid parameter' );
             {$EndIf}
              CreateBuffer := Invalid_Parameter;
              Exit;
            End;
       { Stop the program if the buffer is missing }
        If Sound.Samples = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' stopping, No buffer!' );
             {$EndIf}
              RunError( Invalid_Pointer );
            End;
        Sound.Type3D := False;
       { Check for identical parameters }
        If ( Sound.Channels = Current_Channels ) and
           ( Sound.Bits_Per_Sample = Current_Bits_Per_Sample ) and
           ( Sound.Samples_Per_Second = Current_Samples_Per_Second )
          then
            Begin
             { Make identical buffer for the translation }
              GetMem_Lock( Sound.Resample.Samples, Sound.Length );
              If Sound.Resample.Samples = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, allocation error' );
                   {$EndIf}
                    CreateBuffer := Heap_Overflow;
                    Exit;
                  End;
              FillChar( Sound.Resample.Samples^, Sound.Length, #0 );
              Move( Sound.Samples^, Sound.Resample.Samples^, Sound.Length );
              Sound.Resample.Length := Sound.Length;
              Sound.Resample.Channels := Sound.Channels;
              Sound.Resample.Bits_Per_Sample := Sound.Bits_Per_Sample;
              Sound.Resample.Samples_Per_Second := Sound.Samples_Per_Second;
            End
          else
            Begin
             { Set things up for a resampling }
              Resampler.Start( Blend_Extra_Channels );
             { Set up the source }
              With Sound do
                My_Result := Resampler.Set_Up_Source( Samples^, Length, Samples_Per_Second, Channels, Bits_Per_Sample );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Up_Source error', My_Result );
                   {$EndIf}
                    CreateBuffer := My_Result;
                    Resampler.Finish;
                    Exit;
                  End;
             { Set up the new destination }
              Ratio := Current_Samples_Per_Second div Sound.Samples_Per_Second;
              Total_Samples := Sound.Length div ( Sound.Channels * Calculate_Bytes_Per_Sample( Sound.Bits_Per_Sample ) );
              Sound.Resample.Samples := Nil;
              Sound.Resample.Length := Calculate_Buffer_Needed( Current_Channels, Current_Bits_Per_Sample,
                                                                Total_Samples, Ratio );
              GetMem_Lock( Sound.Resample.Samples, Sound.Resample.Length );
              If Sound.Resample.Samples = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, allocation error' );
                   {$EndIf}
                    CreateBuffer := Heap_Overflow;
                    Exit;
                  End;
              Sound.Resample.Channels := Current_Channels;
              Sound.Resample.Bits_Per_Sample := Current_Bits_Per_Sample;
              Sound.Resample.Samples_Per_Second := Current_Samples_Per_Second;
              FillChar( Sound.Resample.Samples^, Sound.Resample.Length, #0 );
              My_Result := Resampler.Set_Up_Destination( Sound.Resample );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Up_Destination error', My_Result );
                   {$EndIf}
                    CreateBuffer := My_Result;
                    Resampler.Finish;
                    Exit;
                  End;
             { Perform the resampling }
              My_Result := Resampler.Resample;
              Resampler.Finish;
            End;
       { Set the return code }
        CreateBuffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Primary Buffer Type - Create 3D Buffer.

    This method creates a sound 3-dimensional
    buffer.  It returns zero if successful, other-
    wise an error code.

*************************************************)

    Function Primary_Buffer_Type.Create3DBuffer( Var Sound: Buffer2_Type ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Create3DBuffer';
      Var
        My_Result: LongInt;
        Total_Samples: LongWord;
        Ratio: Single;
        Resampler: Resampler_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
        TWriteLnInt( Trace_File, Title + ' --- Channels: ', Sound.Channels );
        TWriteLnInt( Trace_File, Title + ' --- Bits Per Sample: ', Sound.Bits_Per_Sample );
        TWriteLnInt( Trace_File, Title + ' --- Samples Per Second: ', Sound.Samples_Per_Second );
       {$EndIf}
       { Initialize the result variable }
        My_Result := 0;
       { Exit if buffer parameters are not logical }
        If ( Sound.Bits_Per_Sample < 2 ) or ( Sound.Channels < 1 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, invalid parameter' );
             {$EndIf}
              Create3DBuffer := Invalid_Parameter;
              Exit;
            End;
        If Sound.Samples = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' stopping, No buffer!' );
             {$EndIf}
              RunError( Invalid_Pointer );
            End;
        Sound.Type3D := True;
        If ( Sound.Channels = Current_Channels ) and
           ( Sound.Bits_Per_Sample = Current_Bits_Per_Sample ) and
           ( Sound.Samples_Per_Second = Current_Samples_Per_Second )
          then
            Begin
             { Make identical buffer for the translation }
              GetMem_Lock( Sound.Resample.Samples, Sound.Length );
              If Sound.Resample.Samples = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, allocation error' );
                   {$EndIf}
                    Create3DBuffer := Heap_Overflow;
                    Exit;
                  End;
              FillChar( Sound.Resample.Samples^, Sound.Length, #0 );
              Move( Sound.Samples^, Sound.Resample.Samples^, Sound.Length );
              Sound.Resample.Length := Sound.Length;
              Sound.Resample.Channels := Sound.Channels;
              Sound.Resample.Bits_Per_Sample := Sound.Bits_Per_Sample;
              Sound.Resample.Samples_Per_Second := Sound.Samples_Per_Second;
            End
          else
            Begin
             { Set things up for a resampling }
              Resampler.Start( Blend_Extra_Channels );
             { Set up the source }
              With Sound do
                My_Result := Resampler.Set_Up_Source( Samples^, Length, Samples_Per_Second, Channels, Bits_Per_Sample );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Up_Source error', My_Result );
                   {$EndIf}
                    Create3DBuffer := My_Result;
                    Resampler.Finish;
                    Exit;
                  End;
             { Set up the new destination }
              Ratio := Current_Samples_Per_Second div Sound.Samples_Per_Second;
              Total_Samples := Sound.Length div ( Sound.Channels * Calculate_Bytes_Per_Sample( Sound.Bits_Per_Sample ) );
              Sound.Resample.Samples := Nil;
              Sound.Resample.Length := Calculate_Buffer_Needed( Current_Channels, Current_Bits_Per_Sample,
                                                                Total_Samples, Ratio );
              GetMem_Lock( Sound.Resample.Samples, Sound.Resample.Length );
              If Sound.Resample.Samples = Nil
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' exiting, allocation error' );
                   {$EndIf}
                    Create3DBuffer := Heap_Overflow;
                    Exit;
                  End;
              Sound.Resample.Channels := Current_Channels;
              Sound.Resample.Bits_Per_Sample := Current_Bits_Per_Sample;
              Sound.Resample.Samples_Per_Second := Current_Samples_Per_Second;
              FillChar( Sound.Resample.Samples^, Sound.Resample.Length, #0 );
              My_Result := Resampler.Set_Up_Destination( Sound.Resample );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, Set_Up_Destination error', My_Result );
                   {$EndIf}
                    Create3DBuffer := My_Result;
                    Resampler.Finish;
                    Exit;
                  End;
             { Perform the resampling }
              My_Result := Resampler.Resample;
              Resampler.Finish;
            End;
       { Set the return code }
        Create3DBuffer := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Primary Buffer Type - Calculate Doppler Effect.

   This method calculates the sound shift that results from
   moving sound sources and moving listeneres.  It returns
   zero if successful, otherwise an error code.

***********************************************************)

    Function Primary_Buffer_Type.Calculate_Doppler_Effect( Var Sound: Buffer2_Type; Var Result_Ratio: Double ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Calculate_Doppler_Effect';
      Var
        Temp,
        Source_Velocity,
        Observer_Velocity,
        Sound_Direction_Angle,
        Listener_Direction_Angle,
        Velocity_Respective_To_Sound,
        Velocity_Respective_To_Listener: Extended;
        Line_Of_Sight,
        Sound_Position,
        Sound_Velocity,
        Listener_Position,
        Listener_Velocity: Vector_3D_Type;
        Real_Frequency,
        Apparent_Frequency,
        Doppler_Factor_Change: My_Real_Type;
        My_Result: LongInt;
        Sound_Moving,
        Listener_Moving: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        With Sound.Data3D.Velocity do
          Sound_Moving := ( Abs( X ) > Too_Small ) or ( Abs( Y ) > Too_Small ) or ( Abs( Z ) > Too_Small );
        With Listener_Data.Velocity do
          Listener_Moving := ( Abs( X ) > Too_Small ) or ( Abs( Y ) > Too_Small ) or ( Abs( Z ) > Too_Small );
        If Sound_Moving or Listener_Moving
          then
            Begin
             { Initialize local variables }
              Sound_Position := Sound.Data3D.Position;
              Sound_Velocity := Sound.Data3D.Velocity;
              Listener_Position := Listener_Data.Position;
              Listener_Velocity := Listener_Data.Velocity;
              Real_Frequency := Current_Samples_Per_Second;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- Sound_Position is ' + ToString( Sound_Position.X ) +
                        ', ' + ToString( Sound_Position.Y ) + ', ' + ToString( Sound_Position.Z ) );
             {$EndIf}
             { Calculate the angle between the source velocity and listener line of sight to the source }
              Make_Vector( Listener_Position, Sound_Position, Line_Of_Sight );
              Normalize( Line_Of_Sight );
              If Sound_Moving
                then
                  Begin
                    Dot_Product( Sound_Velocity, Line_Of_Sight, Sound_Direction_Angle );
                    Temp := 1.0 - Abs( Sound_Direction_Angle );
                   { Calculate the source velocity }
                    Vector_Magnitude( Sound_Velocity, Source_Velocity );
                   { Calculate the velocity respective to the source at an angle }
                    Velocity_respective_To_Listener := Source_Velocity * Cos( Temp );
                   { Source velocity is Negative when moving toward observer, Positive when moving away }
                    If Sound_Direction_Angle > Float_Zero
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + '--- Sound source is moving away from listener' );
                         {$EndIf}
                          Velocity_Respective_To_Listener := Abs( Velocity_Respective_To_Listener /
                                                                  Listener_Data.Distance_Factor );
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + '--- Sound source is moving toward listener' );
                         {$EndIf}
                          Velocity_Respective_To_Listener := -Abs( Velocity_Respective_To_Listener /
                                                                   Listener_Data.Distance_Factor );
                        End;
                  End
                else
                  Velocity_Respective_To_Listener := Float_Zero;
              If Listener_Moving
                then
                  Begin
                    Dot_Product( Listener_Velocity, Line_Of_Sight, Listener_Direction_Angle );
                    Temp := 1.0 - Abs( Listener_Direction_Angle );
                   { Calculate the source velocity }
                    Vector_Magnitude( Listener_Velocity, Observer_Velocity );
                   { Calculate the velocity respective to the source at an angle }
                    Velocity_Respective_To_Sound := Observer_Velocity * Cos( Temp );
                   { Observer velocity is Positive when moving toward source, Negative when moving away }
                    If Listener_Direction_Angle > Float_Zero
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + '--- Listener is moving towards sound source' );
                         {$EndIf}
                          Velocity_Respective_To_Sound := Abs( Velocity_Respective_To_Sound /
                                                               Listener_Data.Distance_Factor );
                        End
                      else
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, Title + '--- Listener is moving away from sound source' );
                         {$EndIf}
                          Velocity_Respective_To_Sound := -Abs( Velocity_Respective_To_Sound /
                                                                Listener_Data.Distance_Factor );
                        End
                  End
                else
                  Velocity_Respective_To_Sound := Float_Zero;
             { Now we can calculate the doppler frequency shift }
              Temp := ( Listener_Data.Sound_Velocity_In_Medium + Velocity_Respective_To_Listener );
             { Apparent_Frequency := ( ( Sound_Velocity_In_Medium + Observer_Velocity ) /
                                       ( Sound_Velocity_In_Medium + Source_Velocity ) ) * Real_Frequency }
              If Temp > Float_Zero
                then
                  Apparent_Frequency := ( ( Listener_Data.Sound_Velocity_In_Medium + Velocity_Respective_To_Sound ) /
                                          Temp ) * Real_Frequency
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- Velocity is too fast to hear properly in the medium' );
                   {$EndIf}
                   { Moving faster than the speed of sound in the medium, we really would hear only booms }
                    Apparent_Frequency := Real_Frequency;
                  End;
             { Normally Result_Ratio should be ( Apparent_Frequency / Real_Frequency,
               but we have Doppler_Factor to contend with }
             { Figure out the doppler factor change here }
              Doppler_Factor_Change := ( Apparent_Frequency - Real_Frequency ) * Listener_Data.Doppler_Factor;
              If Listener_Data.Doppler_Factor > Float_Zero
                then
                  Result_Ratio := ( ( Real_Frequency + Doppler_Factor_Change ) / Real_Frequency )
                else
                  Result_Ratio := Float_Zero;
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- Real_Frequency is ' + ToString( Real_Frequency ) );
              TWriteLn( Trace_File, Title + ' --- Apparent_Frequency is ' + ToString( Apparent_Frequency ) );
              TWriteLn( Trace_File, Title + ' --- Doppler_Factor adjusted frequency is ' +
                        ToString( Real_Frequency + Doppler_Factor_Change ) );
              TWriteLn( Trace_File, Title + ' --- Result_Ratio comes to  ' + ToString( Result_Ratio ) )
             {$EndIf}
            End;
       { Set the return code }
        Calculate_Doppler_Effect := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Primary Buffer Type - Start sound.

   This function starts a sound playing on the
   system sound-system.  If looping is true,
   the sound will be continiously looped until
   stopped with Sound_Stop, otherwise it's only
   played once.  It returns zero if successful,
   otherwise an error code.

*************************************************)

    Function Primary_Buffer_Type.Start_Sound( Var Sound: Buffer2_Type; Looping: Boolean ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Start_Sound';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the structure }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Start_Sound := My_Result;
              Exit;
            End;
       { Skip if the sound doesn't exist or it we would never hear it }
        If ( Sound.Samples <> Nil ) and ( Listener_Data.Sound_Medium <> Space )
          then
            My_Result := Start_Sound_Internal( Sound, Looping );
       { Set the return code }
        Start_Sound := My_Result;
       { Release the sound structures }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error ' , My_Result );
             {$EndIF}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error ' , My_Result );
             {$EndIF}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Primary Buffer Type - Stop sound.

    This method stops the sound of the supplied
    buffer from playing.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Primary_Buffer_Type.Stop_Sound( Var Sound: Buffer2_Type ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Stop_Sound';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Reserve the structures }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Stop_Sound := My_Result;
              Exit;
            End;
        My_Result := Stop_Sound_Internal( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Stop_Sound_Internal error ', My_Result );
             {$EndIf}
            End;
       { Release the structures }
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
            End;
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ':  Release_Fast error ', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Stop_Sound := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Primary Buffer Type - Calculate 3-dimensional Sound.

   This method calculates the sound levels for the various
   channels at where they would be for the given positions.
   It returns zero if successful, otherwise it returns an
   error code.

***********************************************************)

    Function Primary_Buffer_Type.Calculate_3D_Sound( Var Sound: Buffer2_Type ): LongInt;
      Var
        Sound_Position: Vector_3D_Type;
        Cone_Volume,
        Distance_Volume: My_Real_Type;
        Degree_Angle: LongInt;

     (* This sub-procedure calculates the direction volume *)
      Function Calculate_Strength( Var Current_Heading: Vector_3D_Type ): Byte;
        Const
          Title = 'Primary_Buffer_Type.Calculate_3D_Sound.Calculate_Strength';
        Var
          Temp_Angle: Extended;
          Direction_Volume: My_Real_Type;
        Begin
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' starting' );
         {$EndIf}
          Dot_Product( Current_Heading, Sound_Position, Temp_Angle );
         { Figure out the degree angle }
          Degree_Angle := Trunc( ( 1.0 - Temp_Angle ) * 90.0 );
         { Determine the sound strength by it's offset from the direction }
          If Degree_Angle < Direction_Inside_Cone
            then
              Direction_Volume := 1.0
            else
              If Degree_Angle < Direction_Outside_Cone
                then
                  Direction_Volume := 1.0 - ( ( Degree_Angle - Direction_Inside_Cone ) /
                                              ( Direction_Outside_Cone - Direction_Inside_Cone ) )
                else
                  Direction_Volume := Float_Zero;
         { Clamp the direction volume just in case }
          Clamp( Direction_Volume );
         { Finally calculate the strength of the sound }
          Calculate_Strength := Trunc( ( Distance_Volume * Cone_Volume * Direction_Volume ) * 255.0 );
         {$IfDef Trace}
          TWriteLn( Trace_File, Title + ' finished' );
         {$EndIf}
        End;

      Const
        Title = 'Primary_Buffer_Type.Calculate_3D_Sound';
      Var
        Temp_Angle: Extended;
        Left_Heading,
        Right_Heading,
        Sound_Heading,
        Distance_Vector,
        Forward_Heading,
        Listener_Heading,
        Back_Left_Heading,
        Back_Right_Heading,
        Forward_Left_Heading,
        Forward_Right_Heading: Vector_3D_Type;
        Distance,
        Maximum_Distance,
        Minimum_Distance: My_Real_Type;
        Inside_Cone_Angle,
        Outside_Cone_Angle: Integer;
        Left,
        Right,
        Back_Left,
        Back_Right,
        Front_Left,
        Front_Right,
        Front_Center,
        Low_Frequency: Byte;
        No_ByPass: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Calculate_3D_Sound := 0;
       { Initialize the sound values }
        Left := 0;
        Right := 0;
        Back_Left := 0;
        Back_Right := 0;
        Front_Left := 0;
        Front_Right := 0;
        Front_Center := 0;
        Low_Frequency := 0;
       { Set up the listener position }
        Listener_Heading := Listener_Data.Orientation_Front;
       { To simplify things we're setting the sound position relative to the listener position }
        Make_Vector( Listener_Data.Position, Sound.Data3D.Position, Sound_Position );
        Sound_Heading := Sound.Data3D.Orientation;
       { Figure out the distance from the sound source to listener }
        Distance_Vector := Sound_Position;
        Maximum_Distance := Abs( Sound.Data3D.Maximum_Distance );
        Distance := Normalize_With_Distance( Distance_Vector );
        If Distance <= Maximum_Distance
          then
            Begin
              Minimum_Distance := Abs( Sound.Data3D.Minimum_Distance );
             { Calculate volume level by distance }
              If Distance <= Minimum_Distance
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- closer then Minimum_Distance' );
                   {$EndIf}
                    Distance_Volume := 1.0;
                  End
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- between Minimum_Distance and Maximum_Distance' );
                   {$EndIf}
                    If Listener_Data.Roll_Off_Factor < 0.0001
                      then
                        Distance_Volume := 1.0
                      else
                        Case Listener_Data.Distance_Calculation of
                          Linear:
                            Distance_Volume := 1.0 - Listener_Data.Roll_Off_Factor *
                                               ( ( Distance - Minimum_Distance ) / ( Maximum_Distance - Minimum_Distance ) );
                          Inverse:
                            Distance_Volume := Listener_Data.Roll_Off_Factor /
                                               ( ( Distance - Minimum_Distance ) * Listener_Data.Distance_Factor );
                          Exponent:
                            Begin
                              Distance_Volume := ( Distance - Minimum_Distance ) * Listener_Data.Distance_Factor;
                              Distance_Volume := Listener_Data.Roll_Off_Factor / ( Distance_Volume * Distance_Volume );
                            End;
                        End; {case}
                    Clamp( Distance_Volume );
                  End;
             { Calculate volume level by Sound source location and sound heading }
              Inside_Cone_Angle := Sound.Data3D.Inside_Cone_Angle;
              Outside_Cone_Angle := Sound.Data3D.Outside_Cone_Angle;
             { Any cone angle greater than 180 degrees makes no sense }
              If Inside_Cone_Angle > 180
                then
                  Inside_Cone_Angle := 180;
              If Outside_Cone_Angle > 180
                then
                  Outside_Cone_Angle := 180;
              Dot_Product( Sound_Heading, Sound_Position, Temp_Angle );
             { Convert the angle to degrees }
              Degree_Angle := Trunc( ( 1.0 - Abs( Temp_Angle ) ) * 90.0 );
             { Figure out where in the cones our value is }
              If Degree_Angle <= Inside_Cone_Angle
                then
                  Begin
                   { We're within the inside cone }
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ' --- Inside Cone' );
                   {$EndIf}
                    Cone_Volume := 1.0;
                  End
                else
                  If Degree_Angle <= Outside_Cone_Angle
                    then
                      Begin
                       { We're between the inside cone and the outside cone }
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' --- Outside Cone' );
                       {$EndIf}
                        Cone_Volume := 1.0 - ( ( Degree_Angle - Inside_Cone_Angle ) /
                                               ( Outside_Cone_Angle - Inside_Cone_Angle ) );
                      End
                    else
                      Begin
                       { We're outside of the cones }
                       {$IfDef Trace}
                        TWriteLn( Trace_File, Title + ' --- Out of cone ranges' );
                       {$EndIf}
                        Cone_Volume := Sound.Data3D.Cone_Outside_Volume / -10000.0;
                      End;
             { Clamp the cone volume just in case }
              Clamp( Cone_Volume );
             { The sound level for the low frequency or single voice can be calculated }
              Low_Frequency := Trunc( ( Distance_Volume * Cone_Volume ) * 255.0 );
              Left := Low_Frequency;
              Right := Low_Frequency;
              Back_Left := Low_Frequency;
              Back_Right := Low_Frequency;
              Front_Left := Low_Frequency;
              Front_Right := Low_Frequency;
              Front_Center := Low_Frequency;
             { Skip the directional support if mode disabled }
              No_ByPass := Sound.Data3D.Mode <> DS3DMode_Disable;
             { Calculate the volume level for each of the directions }
              If ( Current_Channels >= 2 ) and No_ByPass
                then
                  Begin
                   { Calculate the volume level for the left and right directions }
                    If Sound.Data3D.Mode = DS3DMode_HeadRelative
                      then
                        Begin
                         { Position, Velocity and Orientation are relative to listener's parameters }
                          Left_Heading := Left_Vector;
                          Right_Heading := Right_Vector;
                        End
                      else
                        Begin
                         { Position, Velocity and Orientation are absolute }
                         { Use cross product to get the surface normal of the listener's head }
                          Cross_Product( Listener_Data.Orientation_Front, Listener_Data.Orientation_Top, Left_Heading );
                         { Right_Heading is the negative of the left heading }
                          Vector_Subtract( Zero_Vector, Left_Heading, Right_Heading );
                        End;
                   { Calculate the left sound }
                    Left := Calculate_Strength( Left_Heading );
                    If Degree_Angle > 90
                      then
                        Begin
                         { The right channel's voice could be delayed by 1 ms for more realism }
                        End;
                   { Calculate the right sound }
                    Right := Calculate_Strength( Right_Heading );
                    If Degree_Angle > 90
                      then
                        Begin
                         { The left channel's voice could be delayed by 1 ms for more realism }
                        End;
                   { Set up the other channels }
                    Back_Left := Left;
                    Front_Left := Left;
                    Back_Right := Right;
                    Front_Right := Right;
                  End;
              If ( Current_Channels >= 3 ) and No_Bypass
                then
                  Begin
                   { Calculate the volume level for the center front direction }
                    If Sound.Data3D.Mode = DS3DMode_HeadRelative
                      then
                        Begin
                         { Position, Velocity and Orientation are relative to listener's parameters }
                          Forward_Heading := Forward_Vector;
                        End
                      else
                        Begin
                         { Position, Velocity and Orientation are absolute }
                         { Use the listener's head front orientation }
                          Forward_Heading := Listener_Data.Orientation_Front;
                        End;
                   { Calculate the center forward }
                    Front_Center := Calculate_Strength( Forward_Heading );
                  End;
              If ( Current_Channels >= 5 ) and No_Bypass
                then
                  Begin
                   { Calculate the volume level for the front left direction }
                    Vector_Add( Forward_Heading, Left_Heading, Forward_Left_Heading );
                    Normalize( Forward_Left_Heading );
                    Front_Left := Calculate_Strength( Forward_Left_Heading );
                   { Calculate the volume level for the front right direction }
                    Vector_Add( Forward_Heading, Right_Heading, Forward_Right_Heading );
                    Normalize( Forward_Right_Heading );
                    Front_Right := Calculate_Strength( Forward_Right_Heading );
                  End;
              If ( Current_Channels >= 7 ) and No_ByPass
                then
                  Begin
                   { Calculate the volume levels for the back left directions }
                    Vector_Subtract( Zero_Vector, Forward_Right_Heading, Back_Left_Heading );
                    Back_Left := Calculate_Strength( Back_Left_Heading );
                   { Calculate the volume levels for the back right directtions }
                    Vector_Subtract( Zero_Vector, Forward_Left_Heading, Back_Right_Heading );
                    Back_Right := Calculate_Strength( Back_Right_Heading );
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' --- Further than maximum distance' );
             {$EndIf}
            End;
        Sound.Volume_Array[ 1 ] := Front_Left;
        Sound.Volume_Array[ 2 ] := Front_Right;
        Sound.Volume_Array[ 3 ] := Front_Center;
        Sound.Volume_Array[ 4 ] := Low_Frequency;
        Sound.Volume_Array[ 5 ] := Left;
        Sound.Volume_Array[ 6 ] := Right;
        Sound.Volume_Array[ 7 ] := Back_Left;
        Sound.Volume_Array[ 8 ] := Back_Right;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

(*************************************************

  Function:  Primary Buffer Type - Load Wave.

   This method reads in the file specified by the
   supplied filename, storing it in a sound
   buffer.  It returns zero if successful, other-
   wise an error code.

*************************************************)

    Function Primary_Buffer_Type.Load_Wave( Var Sound: Buffer2_Type; FileName: String; Buffer3D: Boolean ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Load_Wave';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Set default return code }
        Load_Wave := 0;
       { Reserve the structures }
        My_Result := Reserve_With_Fast( Sound );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Reserve_With_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Reserve_With_Fast error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
              Exit;
            End;
       { Load the structure }
        My_Result := Load_Wave_Internal( Sound, FileName );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, Load_Wave_Internal error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
            End
          else
            Begin
             { Create the buffer }
              If Buffer3D
                then
                  My_Result := Create3DBuffer( Sound )
                else
                  My_Result := CreateBuffer( Sound );
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, CreateBuffer error', My_Result );
                   {$EndIf}
                    Load_Wave := My_Result;
                  End;
            End;
       { Release the structures }
        My_Result := Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Release_Fast error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
            End;
        My_Result := Sound.Release_Fast;
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.' + Title + ': Sound.Release_Fast error', My_Result );
             {$EndIf}
              Load_Wave := My_Result;
            End;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Primary Buffer Type - Valid structure.

    This method must returns true if the structure
    is valid, otherwise false.

*************************************************)

    Function Primary_Buffer_Type.Valid_Structure: Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       { Set return value }
        Valid_Structure := ID = Identity;
      End;

(*************************************************

  Function:  Primary Buffer Type - Invalid structure.

    This method must returns true if the structure
    is invalid, otherwise false.

*************************************************)

    Function Primary_Buffer_Type.Invalid_Structure: Boolean;
     {$IfDef FreePascal} Inline; {$EndIf}
      Begin
       { Set return value }
        Invalid_Structure := ID <> Identity;
      End;

(***********************************************************

  Function:  Primary Buffer Type - Load Wave Internal.

    This method reads in the file specified by the supplied
    filename, storing it in a sound buffer.  It returns
    zero if successful, otherwise an error code.

***********************************************************)

    Const
      Wave_Format_PCM = 1;
      Wave_Format_IEEE_Float = 3;
      Wave_Format_ALaw = 6;
      Wave_Format_MuLaw = 7;
      Wave_Format_Extensible = $FFFE;

      ValidID:     Char4 = 'RIFF';
      ValidFormat: Char4 = 'WAVE';
      ValidSubID:  Char4 = 'fmt ';
      ValidSubID2: Char4 = 'data';

    Type
     { These structures define parts of the file - DO NOT CHANGE! }
      File_Header_Type = packed Record
                           ChunkID: Char4;
                           ChunkSize: LongWord;
                           ChunkFormat: Char4;
                         End;
      Format_Sub_Type = packed Record
                          SubChunkID: Char4;
                          SubChunkSize: LongWord;
                          Audio_Format,
                          Channels: Word;
                          Sample_Rate,
                          Byte_Rate: LongWord;  { Average per second }
                          Block_Align,
                          Bits_Per_Sample: word;
                        End;
      Data_Header_Type = packed Record
                           SubChunkID: Char4;
                           SubChunkSize: LongWord;
                         End;

    Function Primary_Buffer_Type.Load_Wave_Internal( Var Sound: Buffer2_Type; FileName: String ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Load_Wave_Internal';
      Var
        Indexer,
        My_Result: LongInt;
        Data_Size: LongWord;
        Input_File: File;
        File_Header: File_Header_Type;
        Audio_Header: Format_Sub_Type;
        Data_Header: Data_Header_Type;
        Extra: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Initialize the variables }
        My_Result := 0;
       { Assign the file the filename }
        Assign( Input_File, FileName );
       { Open the file }
        My_Result := File_Reset( Input_File, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Reset error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              Exit;
            End;
       { Read in the header }
        FillChar( File_Header, SizeOf( File_Header ), #0 );
        My_Result := File_Read( Input_File, File_Header, SizeOf( File_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( File_Header ) error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              My_Result := File_Close( Input_File );
              Exit;
            End;
        If ( File_Header.ChunkID <> ValidID ) or ( File_Header.ChunkFormat <> ValidFormat )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Not a wave file' );
             {$EndIf}
              Load_Wave_Internal := Invalid_Format;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Read in the audio header }
        FillChar( Audio_Header, SizeOf( Audio_Header ), #0 );
        My_Result := File_Read( Input_File, Audio_Header, SizeOf( Audio_Header ) );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Audio_Header ) error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              My_Result := File_Close( Input_File );
              Exit;
            End;
        If Audio_Header.SubChunkID <> ValidSubID
          then
            Begin
             {$IfDef Trace}
             {$IfDef SpeedPascal}
              TWriteLn( Trace_File, Title + ' exiting, Wave file format error' );
             {$Else}
              TWriteLn( Trace_File, Title + ' exiting, Wave file format error: ' + Audio_Header.SubChunkID );
             {$EndIf}
             {$EndIf} {Trace}
              Load_Wave_Internal := Invalid_Format;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Check the format }
        If ( Audio_Header.Audio_Format <> Wave_Format_PCM )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Data compression is unsupported' );
             {$EndIf}
              Load_Wave_Internal := Invalid_Format;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Read in any extra data in the chunk }
        If Audio_Header.SubChunkSize > ( SizeOf( Format_Sub_type ) - 8 )
          then
            Begin
              Indexer := Audio_Header.SubChunkSize;
              While ( Indexer > ( SizeOf( Format_Sub_Type ) - 8 ) ) and ( My_Result = 0 ) do
                Begin
                  My_Result := File_Read( Input_File, Extra, 1 );
                  Dec( Indexer );
                End;
              If My_Result <> 0
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Extra ) error', My_Result );
                   {$EndIf}
                    Load_Wave_Internal := My_Result;
                    My_Result := File_Close( Input_File );
                    Exit;
                  End;
            End;
       { Read in any extra chunks until we hit the data }
        Repeat
          FillChar( Data_Header, SizeOf( Data_Header ), #0 );
          My_Result := File_Read( Input_File, Data_Header, SizeOf( Data_Header ) );
          If My_Result <> 0
            then
              Begin
               {$IfDef Trace}
                TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Data_Header ) error', My_Result );
               {$EndIf}
                Load_Wave_Internal := My_Result;
                My_Result := File_Close( Input_File );
                Exit;
              End;
         {$IfDef Trace}
         {$IfNDef SpeedPascal}
          TWriteLn( Trace_File, Title + ': *** SubChunkId is ' + Data_Header.SubChunkID );
         {$EndIf}
         {$EndIf} {Trace}
          If Data_Header.SubChunkID <> ValidSubID2
            then
              Begin
               { Read and discard the extra data }
                Indexer := Data_Header.SubChunkSize;
               {$I-} { Disable I/O error checking }
                While ( Indexer > 0 ) and ( My_Result = 0 ) do
                  Begin
                    My_Result := File_Read( Input_File, Extra, 1 );
                    Dec( Indexer );
                  End;
               {$I+} { Enable I/O error checking }
                If My_Result <> 0
                  then
                    Begin
                     {$IfDef Trace}
                      TWriteLnInt( Trace_File, Title + ' exiting, File_Read( Extra ) error', My_Result );
                     {$EndIf}
                      Load_Wave_Internal := My_Result;
                      My_Result := File_Close( Input_File );
                      Exit;
                    End;
              End;
        Until Data_Header.SubChunkID = ValidSubID2;
       { everything checks out, lets get the specifics }
        Data_Size := Data_Header.SubChunkSize;
        Sound.Length := Data_Header.SubChunkSize;
        Sound.Samples_Per_Second := Audio_Header.Sample_Rate;
        Sound.Bits_Per_Sample := Audio_Header.Bits_Per_Sample;
        Sound.Length_in_MS := 0;
        Sound.Wave_Format := Audio_Header.Audio_Format;
        Sound.Channels := Audio_Header.Channels;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Chunk size is', Data_Size );
        TWriteLnInt( Trace_File, Title + ': Samples per second is', Sound.Samples_Per_Second );
        TWriteLnInt( Trace_File, Title + ': Bits per sample is', Sound.Bits_Per_Sample );
        TWriteLnInt( Trace_File, Title + ': Sound channels is', Sound.Channels );
        TWriteLnInt( Trace_File, title + ': Wave format is', Sound.Wave_Format );
       {$EndIf}
       { Allocate memory buffer for the sound }
        GetMem_Lock( Sound.Samples, Data_Size );
        If Sound.Samples = Nil
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, Memory allocation error' );
             {$EndIf}
              Load_Wave_Internal := Heap_Overflow;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Read in the sound }
        FillChar( Sound.Samples^, Data_Size, #0 );
        My_Result := File_Read( Input_File, Sound.Samples^, Data_Size );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + 'exiting, File_Read( Sound.Sample ) error', My_Result );
             {$EndIf}
              Load_Wave_Internal := My_Result;
              My_Result := File_Close( Input_File );
              Exit;
            End;
       { Close the file }
        My_Result := File_Close( Input_File );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': File_Close error', My_Result );
             {$EndIf}
            End;
       { Set the return code }
        Load_Wave_Internal := My_Result;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished, result is', My_Result );
       {$EndIf}
      End;

(***********************************************************

  Function:  Primary Buffer Type - Stop Sound Internal.

    This method must be replaced by descendents.

***********************************************************)

    Function Primary_Buffer_Type.Stop_Sound_Internal( Var Sound: Buffer2_Type ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Stop_Sound_Internal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' called' );
       {$EndIf}
       {$IfDef ErrorDialog}
        Error_Dialog( 'SoundBse.' + Title + ' was not overridden!', Invalid_Function );
       {$EndIf}
       { Set the return code }
        Stop_Sound_Internal := Invalid_Function;
      End;

(***********************************************************

  Function:  Primary Buffer Type - Start Sound Internal.

    This method must be replaced by descendents.

***********************************************************)

    Function Primary_Buffer_Type.Start_Sound_Internal( Var Sound: Buffer2_Type; Looping: Boolean ): LongInt;
      Const
        Title = 'Primary_Buffer_Type.Start_Sound_Internal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' called' );
       {$EndIf}
       {$IfDef ErrorDialog}
        Error_Dialog( 'SoundBse.' + Title + ' was not overridden!', Invalid_Function );
       {$EndIf}
       { Set the return code }
        Start_Sound_Internal := Invalid_Function;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Constructor:  Buffer2 Type - Start.

    This method starts the buffer
    object, initializing it's most
    important internal variables.

***************************************)

    Constructor Buffer2_Type.Start( Var My_Result: LongInt );
      Const
        Title = 'Buffer2_Type.Start';
      Var
        Indexer: LongWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Semaphore_Object_Type.Initialize( My_Result );
       { Initialize internal variables }
        Samples := Nil;
        Length := 0;
        Bits_Per_Sample := 0;
        Samples_Per_Second := 0;
        Length_In_MS := 0;
        Wave_Format := 0;
        Channels := 0;
        Frequency_Value := 0;
        Type3D := False;
        FillChar( Resample, SizeOf( Resample ), #0 );
        Data3D.Position := Zero_Vector;
        Data3D.Velocity := Zero_Vector;
        Data3D.Orientation := Forward_Vector;
        Normalize( Data3D.Orientation );
        Data3D.Minimum_Distance := 1.0;
        Data3D.Maximum_Distance := 1.0e9;
        Data3D.Mode := DS3DMode_Normal;  { DS3DMode_HeadRelative, DS3DMode_Normal }
        Data3D.Inside_Cone_Angle := 360;
        Data3D.Outside_Cone_Angle := 360;
        Data3D.Cone_Outside_Volume := 0;
        For Indexer := 1 to Default_Channels do
          Volume_Array[ Indexer ] := 255;
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

(***************************************

  Destructor:  Buffer2 Type - Finish.

    This method is called to end use of
    the buffer object.

***************************************)

    Destructor Buffer2_Type.Finish;
      Const
        Title = 'Buffer2_Type.Finish';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
       {$IfDef MixSemaphore}
        My_Result := Request_Mutex_Semaphore( Global_Mix );
       {$EndIf}
       {$IfDef FreePascal}
        Semaphore_Object_Type.Finish;
       {$Else}
        Semaphore_Object_Type.Uninitialize( My_Result );
       {$EndIf}
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ':  Uninitialize error ', My_Result );
             {$EndIf}
            End;
       { Free any internal memory that's being used }
        If Samples <> Nil
          then
            FreeMem_Lock( Samples, Length );
        Samples := Nil;
        Length := 0;
        Bits_Per_Sample := 0;
        Samples_Per_Second := 0;
        Length_In_MS := 0;
        Wave_Format := 0;
        Channels := 0;
        Type3D := False;
        If Resample.Samples <> Nil
          then
            Begin
              FreeMem_Lock( Resample.Samples, Resample.Length );
              Resample.Samples := Nil;
              Resample.Length := 0;
            End;
       {$IfDef MixSemaphore}
        My_Result := Release_Mutex_Semaphore( Global_Mix );
       {$EndIf}
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ' finished with ', My_Result );
       {$EndIf}
      End;

(*************************************************

  Function:  Buffer2 Type - Destroy Buffer.

    This method destroys the sound buffer,
    allowing it to be reused.  It returns zero if
    successful, otherwise an error code.

*************************************************)

    Function Buffer2_Type.DestroyBuffer: LongInt;
      Const
        Title = 'Buffer2_Type.DestroyBuffer';
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := 0;
        If Resample.Samples <> Nil
          then
            Begin
              FreeMem_Lock( Resample.Samples, Resample.Length );
              Resample.Samples := Nil;
              Resample.Length := 0;
            End;
       { Set the return code }
        DestroyBuffer := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Uninitialize.

    This method ends the unit semaphore.

***************************************)

    Procedure Uninitialize; Far;
      Var
        My_Result: LongInt;
      Begin
       { Restore old exit procedure }
        ExitProc := Exit_Routine;
       {$IfDef PTrace}
        WriteOut( 'SoundBse.Uninitialize starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Uninitialize starting' );
       {$EndIf}

       {$IfDef MixSemaphore}
        My_Result := End_Mutex_Semaphore( Global_Mix );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'SoundBse.Uninitialize: End_Mutex_Semaphore error', My_Result );
             {$EndIf}
            End;
       {$EndIf } {Mix}

       {$IfDef Trace}
        TDone( Trace_File, 'Uninitialize finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'SoundBse.Uninitialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This method sets up the unit's
    semaphore.

***************************************)

    Procedure Initialize;
      Var
        My_Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}

       {$IfDef MixSemaphore}
       { Start the unit semaphore }
        My_Result := Start_Mutex_Semaphore( Global_Mix, False );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TDoneInt( Trace_File, 'Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
             {$IfDef ErrorDialog}
              Severe_Error_Dialog( 'SoundBse.Initialize: Start_Mutex_Semaphore error', My_Result );
             {$EndIf}
              RunError( My_Result );
            End;
       {$EndIf} {Mix}

       { Insert new exit procedure in exit chain }
        Exit_Routine := ExitProc;
        ExitProc := @Uninitialize;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Start the unit trace file if needed.
    Initialize unit structures.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'SoundBse starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'SoundBse.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'SoundBse started' );
   {$EndIf}
  End.


