(*****************************************************************************

  FastMath
    Unit version 2.59

  This unit holds optimized routines designed to perform vector math
    operations as quickly as possible.

  Purpose:
    Modern processors incorporate a wide variety of instructions designed to
    enhance tasks involving vector computation.  New instructions have been
    added by various manufacturers permitting the use of additional vector
    instructions.  This unit is designed to take advantage of those vector
    instructions when possible.

  How it works:
    First and foremost, the code attempts to detect exactly which type of
    processor it's working on and which operating system.  Then it alters
    the routines addresses to routines designed to take advantage of any
    advanced instuction sets if possible.

  Features:
    Completely automatic - No further action by calling program is required.

  Warnings:
   Using any debugger to single step through assembler code may alter the
      operation from the normal flow.
    There may possibly be errors in the inline code as I had to do some
      translation of assembly code into machine code by myself.
    I used AMD's instruction manual 26568 - Rev 3.19 to encode the SSE
      instructions, so any errors in that manual may be reflected in my code
        Example:  AddPS appears to be level SSE2, but SubPS appears to be
                  SSE1 in the manual.

  Notes:
    While there are many versions of the various routines, the compiler's
      smart linking should remove the unnecessary versions to reduce code
      size.
    I Upgraded to the newest programmer's manual revision 3.24 but it appears
      that the AddPS and SubPS mismatch hasn't yet been addressed.
    The info I got on the ARM floating point instruction sets were confusing
      to say the least.  Apparently there are four different -incompatible-
      floating point architectures if not more.  Unlike the Intel/AMD world,
      they don't co-exist nor are they all backwards compatible.
    Apparently it's not possible to mix the different floating point
      instruction sets with-in the same unit.  While the compiler can be
      coaxed to compile all the code, it gets passed on to the assembler
      which will not!
    With Arm VFP, some machines will support the use of vectors, while some
      won't allow the control register to be changed.

  Limitations:
    Practically no error checking, if an error occures, program may crash if
      exceptions aren't properly intercepted.
    Due to the uncertantity of record alignment, AVX and SSE code has to use
      Unaligned reads instead of aligned reads which requires more
      instructions for many tasks.
    Several of the routines have been optimised to assume that the W value is
      not going to be used in order to speed up code performance.
    The AMD64 code is only tested with Single and Double due to the fact that
      FreePascal's Extended definition may be a Double depending on OS.
    Even if the processor has enhanced instructions, we have to limit use due
      to the fact that not all operating systems will support them.
    Some ARM code was tested on simulated hardware.

  Versions
    1.00 - Original version designed for OS/2 use on processors with 3DNow!
    1.10 - Added support for DOS
    1.20 - Added extra code for Windows 32
    1.30 - Added support for Virtual Pascal
    1.40 - Updated code.
    1.41 - Fixed 16 bit identification code to work properly.
    1.42 - Updated code to work better with Virtual Pascal
    1.50 - Moved CPU tester code into it's own unit.
    1.60 - Updated code to support Free Pascal compiler.
    1.61 - Minor update to use the Trace unit.
    1.70 - Updated code for newer Free Pascal compilers and Delphi
    2.00 - Added Windows64 code and support for AVX/SSE processors.
    2.10 - Fixed error in AVX 64-bit vector scale routine.
    2.20 - Updated code to work with Linux 64.
    2.21 - Updated code to fix minor errors.
    2.22 - Added Multiply, Divide, Same and Cap routines.
    2.30 - Updated code to provide access to normal routines if needed.
    2.31 - Updated code for tracing.
    2.32 - Fixed assembler error in Cap routine.
    2.33 - Updated code to increase speed with post-pentium processors!
    2.34 - Added support for FMA instructions.
    2.40 - Overhaul of much assembler code to increase performance speed.
    2.41 - Minor code update for windows code.
    2.42 - Added Intel16 code on some routines.
    2.50 - Added ARM 32-bit processor support, unfinished.
    2.51 - Altered Arm32 code due to alignment problems.
    2.52 - Updated SSE code to eliminate unneeded conversion operations.
    2.53 - Moved alignment testing routines to this unit.
    2.54 - Minor code changes to address difference between 64 bit compilers.
    2.55 - Changes to Arm32 code to improve efficiency.
    2.56 - Altered Normalize routines for speedier processing.
    2.57 - Added ARM 64-bit assember code and various improvements.
    2.58 - Optimized several routines.
    2.59 - Alterations for speed.

  Authors:
    Paul Renaud - 2016-2025, 2001-2003, 1999.

  Dedication:
    To God, The Holy Spirit.

  Compilers:
    SpeedPascal/2 versions 1.51+
    VirtualPascal versions 2.1+
    Turbo Pascal versions 6+
    Free Pascal versions 2+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32) - 64 version gives inexplicable errors
    IBM OS/2, EComStation
    Linux Arm(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  This program is free software; you can redistribute it and/or modify it
  under the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
  more details.

  You should have received a copy of the GNU General Public License along
  with this program; if not, write to the Free Software Foundation, Inc.,
  59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

*****************************************************************************)

Unit FastMath;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$O+,F+}  { Set up for Overlays & use far calls }
    {$N+,G+}  { Enable numeric coprocessor & 286 instructions }
   {$EndIf}

   {$IfDef FreePascal}
    {$SmartLink On}  { Turn on smartlinking }
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf}

(***************************************

  Use 3Dnow.

    When set the unit will use 3D-Now
    instructions if the processor
    supports them.  The unit will change
    this value to false if the operating
    system doesn't support those
    instructions.  AMD/Intel only.

***************************************)

    Const
      Use_3DNow: Boolean = True;

(***************************************

  Use SSE.

    When set the unit will use SSE
    instructions if the processor
    supports them.  The unit will change
    this value to false if the operating
    system doesn't support those
    instructions.  AMD/Intel only.

***************************************)

      Use_SSE: Boolean = True;

(***************************************

  Use AVX.

    When set the unit will use AVX
    instructions if the processor
    supports them.  The unit will change
    this value to false if the operating
    system doesn't support those
    instructions.  AMD/Intel only.

***************************************)

      Use_AVX: Boolean = True;

(***************************************

  Use FMA.

    When set the unit will use FMA
    instructions if the processor
    supports them.  The unit will change
    this value to false if the operating
    system doesn't support those
    instructions. AMD/Intel only.

***************************************)

      Use_FMA: Boolean = True;

(***************************************

  Use FPA.

    When set the unit will use FPA
    instructions if the processor
    supports them.  The unit will change
    this value to false if the operating
    system doesn't support those
    instructions. ARM only.

***************************************)

      Use_FPA: Boolean = True;

(***************************************

  Use VFP.

    When set the unit will use VFP
    instructions if the processor
    supports them.  The unit will change
    this value to false if the operating
    system doesn't support those
    instructions. ARM only.

***************************************)

      Use_VFP: Boolean = True;

(***************************************

  Use Neon.

    When set the unit will use Neon
    instructions if available.  The unit
    will change this value to false if
    the operating system doesn't support
    those instructions. ARM only.

***************************************)

      Use_Neon: Boolean = True;

(***************************************

  Use SVE.

    When set the unit will attempt to
    use SVE instructions on doubles if
    available.     ARM only.

***************************************)

      Use_SVE: Boolean = False;

    Type
     { This can be set to Single, Double or Extended }
      My_Real_Type = Single;

     { Defines the matrix types - Do not change! }
      Matrix_4x4 = packed Array[ 0 .. 3, 0 .. 3 ] of My_Real_Type;
      Matrix_1x4 = packed Array[ 0 .. 3 ] of My_Real_Type;

     { These define the vector type - DO NOT CHANGE! }
      Vector_3D_Type = packed Record
                         x,
                         y,
                         z,
                         w: My_Real_Type;
                       End;

     { This defines the point type }
      Point_3D_Type = Vector_3D_Type;

     { Defines the convertion type - DO NOT CHANGE! }
      Integers_Type = packed Record
                        X,
                        Y,
                        Z,
                        W: LongInt;
                      End;

     { This structure must be the same size as Matrix_4x4 }
      Remap_Matrix = packed Record
                       Value0x0,
                       Value0x1,
                       Value0x2,
                       Value0x3,
                       Value1x0,
                       Value1x1,
                       Value1x2,
                       Value1x3,
                       Value2x0,
                       Value2x1,
                       Value2x2,
                       Value2x3,
                       Value3x0,
                       Value3x1,
                       Value3x2,
                       Value3x3: My_Real_Type;
                     End;

    Const
     { This defines the zero vector }
      Zero_Vector: Vector_3D_Type = ( X:0.0; Y:0.0; Z:0.0; W:0.0 );

    Var
     { This holds the value used to set up vectors in the Arm processor }
      Vector_Code: LongInt;

     { This is set if actually using vectors for VFP code }
      Using_VFP_Vectors: Boolean;

(***************************************

  Variable Procedure:  Make Vector.

    This procedure creates a vector from
    two given points.  Neither of the
    points are altered and the result is
    returned in the result variable.

***************************************)

    Var
      Make_Vector: Procedure( Var Init, Term, My_Result: Vector_3D_Type );

(***************************************

  Variable procedure:  Vector Magnitude.

    This procedure computes the
    magnitude of the given vector.  The
    vector is not altered and the result
    is returned in the result variable.

***************************************)

    Var
      Vector_Magnitude: Procedure( Var V: Vector_3D_Type; Var My_Result: Extended );

(*************************************************

  Variable procedure:  Vector Magnitude 2.

    This procedure returns the square of
    the magnitude of the given vector.
    The vector is not altered and the
    result is returned in the result
    variable.

*************************************************)

      Vector_Magnitude2: Procedure( Var V: Vector_3D_Type; Var My_Result: Extended );

(***************************************

  Procedure:  Normalize.

    This procedure normalizes a vector.
    That is it makes the vector's length
    equal to one.

***************************************)

    Procedure Normalize( Var Vector: Vector_3D_Type );

(***************************************

  Function:  Normalize with Distance.

    This procedure normalizes a vector
    plus it returns the vector's
    original length.

***************************************)

    Function Normalize_With_Distance( Var Vector: Vector_3D_Type ): My_Real_Type;

(***************************************

  Procedure:  Absolute Value.

    This procedure takes all the
    elements of a vector and makes them
    positive..

***************************************)

    Var
      Absolute_Value: Procedure( Var Vector: Vector_3D_Type );

(***************************************

  Variable Procedure:  Dot Product.

    This procedure computes the dot
    product of the two given vectors.

***************************************)

    Var
      Dot_Product: Procedure( Var U, V: Vector_3D_Type; Var My_Result: Extended );

(***************************************

  Variable Procedure:  Cross Product.

    This procedure computes the cross
    product between two given vectors.

***************************************)

    Var
      Cross_Product: Procedure( Var U, V, Normal: Vector_3D_Type );

(***************************************

  Variable Procedure:  Vector Add.

    This procedure compute the sum of
    two given vectors.

***************************************)

    Var
      Vector_Add: Procedure( Var A, B, My_Result: Vector_3D_Type );

(***************************************

  Variable Procedure:  Vector Subtract.

    This procedure compute the
    difference of two given vectors.

***************************************)

    Var
      Vector_Subtract: Procedure( Var A, B, My_Result: Vector_3D_Type );

(***************************************

  Variable Procedure:  Vector Scale.

    This procedure multiplies all the
    components of the given vector by
    the scaliar value.

***************************************)

    Var
      Vector_Scale: Procedure( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type );

(***************************************

  Variable Procedure:  Matrix Multiply.

    This procedure multiplies a 4x4
    matrix by a 4x4 matrix and stores
    the result in a 4x4 matrix.

***************************************)

    Var
      Matrix_Multiply: Procedure( Var A, B, My_Result: Matrix_4x4 );

(***************************************

  Variable Procedure:  Vector Multiply.

    This procedure multiplies a vector
    by a matrix returning a vector
    result.

***************************************)

    Var
      Vector_Multiply: Procedure( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 );

(***************************************

  Variable Function:  Same?

    This function returns true if two
    vectors are identifical, otherwise
    it returns false.  The parameters
    are taken as variable only for the
    sake of speed.
    They are not altered.

***************************************)

    Var
      Same: Function( Var Vector1, Vector2: Vector_3D_Type ): Boolean;

(***************************************

  Variable Procedure:  Cap.

    This procedure takes the given
    vector and caps the values to the
    second values so that they must be
    less than or equal to the the
    limiting values.

***************************************)

    Var
      Cap: Procedure( Var Vector, Limit: Vector_3D_Type );

(***************************************

  Procedure:  Matrix Identidy.

    This procedure creates a identity
    matrix.

***************************************)

    Procedure Matrix_Identity( Var A: Matrix_4x4 );

(***************************************

  Variable Procedure:  Multiply.

    This procedure multiplies each
    element of the first vector with
    each element of the second vector
    and returns the result.

***************************************)

    Var
      Multiply: Procedure( Var A, B, Result: Vector_3D_Type );

(***************************************

  Variable Procedure:  Divide.

    This procedure divides each element
    of the first vector with each
    element of the second vector and
    returns the result.  If any of the
    divisors are zero, it will not
    alter the value in result.

***************************************)

    Var
      Divide: Procedure( Var Value, Divisor, Result: Vector_3D_Type );

(***************************************

  Variable Procedure:  Float To Integer.

    This procedure converts all the
    elements of the supplied vector to
    integers.

***************************************)

    Var
      Float_To_Integer: Procedure( Var Vector: Vector_3D_Type; Var Result: Integers_Type );

(***************************************

  Procedure:  Make Vector normal.

    This procedure creates a vector from
    two given points using normal code.
    This is supplied for testing
    purposes only.

***************************************)

    Procedure Make_Vector_Normal( Var Init, Term, My_Result: Vector_3D_Type );

(***************************************

  Procedure:  Vector Magnitude normal.

    This procedure computes the
    magnitude of the given vector.  This
    is supplied for testing purposes
    only.

***************************************)

    Procedure Vector_Magnitude_Normal( Var V: Vector_3D_Type; Var My_Result: Extended );

(***************************************

  Procedure:  Vector Magnitude2 normal.

    This procedure computes the square
    magnitude of the given vector.  This
    is supplied for testing purposes
    only.

***************************************)

    Procedure Vector_Magnitude2_Normal( Var V: Vector_3D_Type; Var My_Result: Extended );

(***************************************

  Procedure:  Dot Product normal.

    This procedure computes the dot
    product of the two given vectors.
    This is supplied for testing
    purposes only.

***************************************)

    Procedure Dot_Product_Normal( Var U, V: Vector_3D_Type; Var My_Result: Extended );

(***************************************

  Procedure:  Cross Product normal.

    This procedure computes the cross
    product between two given vectors.
    This is supplied  for testing
    purposes only.

***************************************)

    Procedure Cross_Product_Normal( Var U, V, Normal: Vector_3D_Type );

(***************************************

  Procedure:  Vector Add normal.

    This procedure compute the sum of
    two given vectors.  This is supplied
    for testing purposes only.

***************************************)

    Procedure Vector_Add_Normal( Var A, B, My_Result: Vector_3D_Type );

(***************************************

  Procedure:  Vector Subtract normal.

    This procedure computes the
    difference of two given vectors.
    This is supplied for testing
    purposes only.

***************************************)

    Procedure Vector_Subtract_Normal( Var A, B, My_Result: Vector_3D_Type );

(***************************************

  Procedure:  Matrix Multiply normal.

    This procedure multiplies a 4x4
    matrix by a 4x4 matrix and stores
    the result in a 4x4 matrix.  This
    is supplied for testing purposes
    only.

***************************************)

    Procedure Matrix_Multiply_Normal( Var A, B, My_Result: Matrix_4x4 );

(***************************************

  Procedure:  Vector Multiply normal.

    This procedure multiplies a vector
    by a matrix returning a vector
    result.  This is supplied for
    testing purposes only.

***************************************)

    Procedure Vector_Multiply_Normal( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 );

(***************************************

  Procedure:  Vector Scale normal.

    This procedure multiplies all the
    components of the given vector by
    the scaliar value.  This is supplied
    for testing purposes only.

***************************************)

    Procedure Vector_Scale_Normal( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type );

(***************************************

  Function:  Same normal?

    This function returns true if the
    two vectors are identifical, other-
    wise it returns false.  This is
    supplied for testing purposes only.

***************************************)

    Function Same_Normal( Var Vector1, Vector2: Vector_3D_Type ): Boolean;

(***************************************

  Procedure:  Cap normal.

    This procedure takes the given
    vector and caps the values to the
    second values so that they must be
    less than or equal to the the limit
    values.  This is supplied for
    testing purposes only.

***************************************)

    Procedure Cap_Normal( Var Vector, Limit: Vector_3D_Type );

(***************************************

  Procedure:  Multiply normal.

    This procedure multiplies each
    element of the first vector with
    each element of the second vector
    and returns the result.  This is
    supplied for testing purposes only.

***************************************)

    Procedure Multiply_Normal( Var A, B, Result: Vector_3D_Type );

(***************************************

  Procedure:  Divide normal.

    This procedure divides each element
    of the first vector with each
    element of the second vector and
    returns the result.  If any of the
    divisors are zero, it will not alter
    the result.

***************************************)

    Procedure Divide_Normal( Var Value, Divisor, Result: Vector_3D_Type );

(***************************************

  Procedure:  Float To Integer Normal.

    This procedure converts all the
    elements of the supplied vector to
    integers.

***************************************)

    Procedure Float_To_Integer_Normal( Var Vector: Vector_3D_Type; Var Result: Integers_Type );

(***************************************

  Procedure:  Absolute value normal.

    This procedure changes each element
    to it's absolute value.

***************************************)

    Procedure Absolute_Value_Normal( Var Vector: Vector_3D_Type );

(***************************************

  Function:  Aligned Word.

    This function returns true if the
    given structure is aligned on a word
    memory boundery.

***************************************)

    Function AlignedWord( Var Element ): Boolean;

(***************************************

  Function:  Aligned Double word.

    This function returns true if the
    given structure is aligned double
    word memory boundery.

***************************************)

    Function AlignedDoubleWord( Var Element ): Boolean;

{----------------------------------------------------------------------------}

  Implementation

   { This flag signals the compiler to use alternate optimized code }
    {$UnDef Optimize}
    {$Define Optimize}

   { This switch generates faster alternative code }
    {$UnDef Faster}
    {$Define Faster}

   { This switch generates additional debugging code }
    {$UnDef ErrorDialog}
    {$Define ErrorDialog}

   { This switch generates additional tracing code for debugging.
     Note:  Some of the routines may return invalid results with
            this on, but proper results when turned off }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
      CheckCPU,
     {$IfDef Trace}
      StrngUtl,
      Trace,
     {$EndIf}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ECodes;

    {$IfDef FreePascal}
     {$CodeAlign Proc=4}  { Align procedures on double word boundaries }
    {$EndIf} {FP}

    {$IfDef VirtualPascal}
     {&AlignData+}  { Align data on appropiate boundaries }
     {&AlignCode+}  { Align code on double word boundaries }
     {&Speed+}      { Optimize for speed }
    {$EndIf}

    Const
     { Defines the value to be regarded as zero }
      Near_Zero = 0.01;

     { Defines the opcode for FEMMS }
      FEMMS = $0E0F;

     {$IfDef AMD64}
      Test8087 = 3;
     {$EndIf}
     {$IfDef SpeedPascal}
      Test8087 = 3;
     {$EndIf}

     { These define constants used to hold zero }
      Zero_Value_S: Single = 0.0;
      Zero_Value_D: Double = 0.0;
      Zero_Value_E: Extended = 0.0;

     { These hold values used to check alignments }
      Word_Alignment = $01;
      DWord_Alignment = $03;

     { This defines a return value for certain routines }
      Default_Result: Vector_3D_Type = ( X:0.0; Y:0.0; Z:1.0; W:0.0 );

   { Determine if the compiler can support SSE instructions }
    {$IfDef FreePascal}
      {$IfDef Ver3}
        {$IfDef Ver3_0_4}
         {$Note Generated SSE code found to be incorrect! }
          {  $Define KnowSSE  }
          {$UnDef KnowSSE}
        {$Else}
          {$UnDef KnowSSE}
        {$EndIf} {Ver3.0.4}
      {$Else}
        {$IfDef Ver2_6}
          {$Define KnowSSE}
          {$IfDef Arm32}
           {$Warning Assembler may not support coprocessor instructions! }
          {$EndIf}
        {$Else}
          {$UnDef KnowSSE}
        {$EndIf} {V2.6}
      {$EndIf} {Ver3}
    {$Else}
      {$IfDef VirtualPascal}
        {$UnDef KnowSSE}
      {$EndIf} {VP}
      {$IfDef TurboPascal}
        {$UnDef KnowSSE}
      {$EndIf} {TP}
      {$IfDef Delphi}
        {$UnDef KnowSSE}
      {$EndIf} {D}
      {$IfDef SpeedPascal}
        {$UnDef KnowSSE}
      {$EndIf} {SP}
    {$EndIf} {FP}

   { Determine if the compiler can support AVX instructions }
    {$IfDef KnowSSE}
     {$IfDef FreePascal}
      {$IfDef Ver3_0_4}
       {$Define KnowAVX}
      {$Else}
       {$IfNDef Ver3_2_0}
        {$UnDef KnowAVX}
       {$EndIf} {Ver3.2.0}
      {$EndIf} {Ver3.0.4}
     {$Else}
      {$UnDef KnowAVX}
     {$EndIf} {FP}
    {$Else}
     {$UnDef KnowAVX}
    {$EndIf} {SSE}

   {$IfDef Trace}
    Var
     { Defines the trace file if needed }
      Trace_File: Trace_File_Type;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  MMX dump.

    This procedure dumps the MMX
    registers for debugging purposes.
    Since my debugger has no previsions
    for showing MMX registers or the
    NFPC stack for that matter, this was
    extreamly valueable.

***************************************)

    Procedure MMX_Dump; Far;
      Type
        MMxRegister = packed Array[ 0 .. 1 ] of Single;
        MMxRegisters = packed Array[ 0 .. 7 ] of MMxRegister;
      Var
        My_Registers: MMxRegisters;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MMX_Dump starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          LEA RAx, My_Registers
          MovQ [ RAx ], MM0
          MovQ [ RAx + 8 ], MM1
          MovQ [ RAx + 16 ], MM2
          MovQ [ RAx + 24 ], MM3
          MovQ [ RAx + 32 ], MM4
          MovQ [ RAx + 40 ], MM5
          MovQ [ RAx + 48 ], MM6
          MovQ [ RAx + 56 ], MM7
        End [ 'RAx', 'MM0', 'MM1', 'MM2', 'MM3', 'MM4', 'MM5', 'MM6', 'MM7' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EDi
          LEA EDi, My_Registers
          Db $0F, $7F, $07       { MovQ [EDi],MM0 }
          Db $0F, $7F, $4F, $08  { MovQ [EDi+8],MM1 }
          Db $0F, $7F, $57, $10  { MovQ [EDi+16],MM2 }
          Db $0F, $7F, $5F, $18  { MovQ [EDi+24],MM3 }
          Db $0F, $7F, $67, $20  { MovQ [EDi+32],MM4 }
          Db $0F, $7F, $6F, $28  { MovQ [EDi+40],MM5 }
          Db $0F, $7F, $77, $30  { MovQ [EDi+48],MM6 }
          Db $0F, $7F, $7F, $38  { MovQ [EDi+56],MM7 }
          Pop EDi
        End;
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MMX_Dump finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set for Vector.

    This function sets up the Arm32 vector math
    coprocessor for vector use.  It returns zero
    if successful, otherwise an error code.

*************************************************)

    Function Set_For_Vector( Length, Stride: Byte ): Word;
      Const
        Title = 'Set_For_Vector';
      Var
        New_Values: LongInt;
        Do_Stride,
        Do_Length: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Set_For_Vector := Out_Of_Range;
        Case Stride of
          1:
            Do_Stride := 0;
          2:
            Do_Stride := 3;
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ' exiting, stride out of range!' );
             {$EndIf}
              Exit;
            End;
        End; {case}
        Case Length of
          1 .. 8:
            Begin
              Do_Length := Pred( Length );
              New_Values := ( Do_Stride shl 20 ) or ( Do_Length shl 16 );
             {$IfDef Arm32}
              Asm
                FMRX R0, FPSCR
                LdR R1, New_Values
                BIC R0, R0, #0x00370000
                OrR R0, R0, R1
                FMXR FPSCR, R0
              End [ 'R0', 'R1' ];
             {$EndIf} {Arm32}
              Set_For_Vector := 0;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': Length out of range!' );
             {$EndIf}
            End;
        End; {case}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Function:  Set up for Vectors?

    This function examines the Arm vector floating
    point system registers to see if it's set up
    for doing vector arithmetic.  It returns
    true if ready, false otherwise.

*************************************************)

    Function Set_Up_For_Vectors: Boolean;
      Const
        Title = 'Set_Up_For_Vectors';
      Var
        Value: LongInt;
        Length,
        Stride: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          FMRX R0, FPSCR
          StR R0, Value
        End [ 'R0' ];
        Stride := ( Value shr 20 ) and 3;
        Length := Succ( ( Value shr 16 ) and 7 );
       {$IfDef Trace}
        TWriteLnInt( Trace_File, Title + ': Vector length is', Length );
        TWriteLnInt( Trace_File, Title + ': Stride value is', Stride );
       {$EndIf}
        Vector_Code := Value;
        Set_Up_For_Vectors := ( Length > 3 ) and ( Stride = 0 );
       {$Else}
        Set_Up_For_Vectors := False;
       {$EndIf} {VFP}
       {$Else}
        Set_Up_For_Vectors := False;
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Absolute Value normal.

    As previously defined.

    Notes:  For some unknown reason,
      the 64 bit version of Free Pascal
      doesn't support using constant
      variables in assembler code, for
      this, I use local variables.

***************************************)

    Procedure Absolute_Value_Normal( Var Vector: Vector_3D_Type );
      Const
        Title = 'Absolute_Value_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Vector do
          Begin
            X := Abs( X );
            Y := Abs( Y );
            Z := Abs( Z );
            W := Abs( W );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The coprocessor version of absolute value *)
    Procedure Absolute_Value_Coprocessor( Var Vector: Vector_3D_Type ); Far;
      Const
        Title = 'Absolute_Value_Coprocessor';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Vector
          FLd [ RAx ].Vector_3D_Type.X
          FAbs
          FStP [ RAx ].Vector_3D_Type.X
          FLd [ RAx ].Vector_3D_Type.Y
          FAbs
          FStP [ RAx ].Vector_3D_Type.Y
          FLd [ RAx ].Vector_3D_Type.Z
          FAbs
          FStP [ RAx ].Vector_3D_Type.Z
          FLd [ RAx ].Vector_3D_Type.W
          FAbs
          FStP [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Case SizeOf( My_Real_Type ) of
          4:
            Asm
              Mov EDi, Vector
              FLd dword ptr [ EDi ].Vector_3D_Type.X
              FAbs
              FStP dword ptr [ EDi ].Vector_3D_Type.X
              FLd dword ptr [ EDi ].Vector_3D_Type.Y
              FAbs
              FStP dword ptr [ EDi ].Vector_3D_Type.Y
              FLd dword ptr [ EDi ].Vector_3D_Type.Z
              FAbs
              FStP dword ptr [ EDi ].Vector_3D_Type.Z
              FLd dword ptr [ EDi ].Vector_3D_Type.W
              FAbs
              FStP dword ptr [ EDi ].Vector_3D_Type.W
              FWait
            End;
          8:
            Asm
              Mov EDi, Vector
              FLd qword ptr [ EDi ].Vector_3D_Type.X
              FAbs
              FStP qword ptr [ EDi ].Vector_3D_Type.X
              FLd qword ptr [ EDi ].Vector_3D_Type.Y
              FAbs
              FStP qword ptr [ EDi ].Vector_3D_Type.Y
              FLd qword ptr [ EDi ].Vector_3D_Type.Z
              FAbs
              FStP qword ptr [ EDi ].Vector_3D_Type.Z
              FLd qword ptr [ EDi ].Vector_3D_Type.W
              FAbs
              FStP qword ptr [ EDi ].Vector_3D_Type.W
              FWait
            End;
          10:
            Asm
              Mov EDi, Vector
              FLd tbyte ptr [ EDi ].Vector_3D_Type.X
              FAbs
              FStP tbyte ptr [ EDi ].Vector_3D_Type.X
              FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
              FAbs
              FStP tbyte ptr [ EDi ].Vector_3D_Type.Y
              FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
              FAbs
              FStP tbyte ptr [ EDi ].Vector_3D_Type.Z
              FLd tbyte ptr [ EDi ].Vector_3D_Type.W
              FAbs
              FStP tbyte ptr [ EDi ].Vector_3D_Type.W
              FWait
            End;
          else
            With Vector do
              Begin
                X := Abs( X );
                Y := Abs( Y );
                Z := Abs( Z );
                W := Abs( W );
              End;
        End; {Case}
       {$Else}
        Asm
          Push EDi
          Mov EDi, Vector
          FLd [ EDi ].Vector_3D_Type.X
          FAbs
          FStP [ EDi ].Vector_3D_Type.X
          FLd [ EDi ].Vector_3D_Type.Y
          FAbs
          FStP [ EDi ].Vector_3D_Type.Y
          FLd [ EDi ].Vector_3D_Type.Z
          FAbs
          FStP [ EDi ].Vector_3D_Type.Z
          FLd [ EDi ].Vector_3D_Type.W
          FAbs
          FStP [ EDi ].Vector_3D_Type.W
          Pop EDi
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          LEs Di, Vector
          FLd [ Es:Di ].Vector_3D_Type.X
          FAbs
          FStP [ Es:Di ].Vector_3D_Type.X
          FLd [ Es:Di ].Vector_3D_Type.Y
          FAbs
          FStP [ Es:Di ].Vector_3D_Type.Y
          FLd [ Es:Di ].Vector_3D_Type.Z
          FAbs
          FStP [ Es:Di ].Vector_3D_Type.Z
          FLd [ Es:Di ].Vector_3D_Type.W
          FAbs
          FStP [ Es:Di ].Vector_3D_Type.W
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
        Case SizeOf( My_Real_Type ) of
          4:
            Begin
             {$IfDef FPA}
{Untested alpha code}
              Asm
                LdR R0, Vector
                LdFS F0, [ R0, Vector_3D_Type.X ]
                AbsS F1, F0
                StFS F1, [ R0, Vector_3D_Type.X ]
                LdFS F0, [ R0, Vector_3D_Type.Y ]
                AbsS F1, F0
                StFS F1, [ R0, Vector_3D_Type.Y ]
                LdFS F0, [ R0, Vector_3D_Type.Z ]
                AbsS F1, F0
                StFS F1, [ R0, Vector_3D_Type.Z ]
                LdFS F0, [ R0, Vector_3D_Type.W ]
                AbsS F1, F0
                StFS F1, [ R0, Vector_3D_Type.W ]
              End [ 'R0', 'F0', 'F1' ];
             {$Else}
             {$IfDef VFP}
              Asm
                LdR R0, Vector
                FLdD D0, [ R0, Vector_3D_Type.X ]
                FLdD D1, [ R0, Vector_3D_Type.Z ]
                FAbsS S0, S0
                FAbsS S1, S1
                FAbsS S2, S2
                FAbsS S3, S3
                FStD D0, [ R0, Vector_3D_Type.X ]
                FStD D1, [ R0, Vector_3D_Type.Z ]
              End [ 'R0', 'D0', 'D1' ];
             {$Else}
              With Vector do
                Begin
                  X := Abs( X );
                  Y := Abs( Y );
                  Z := Abs( Z );
                  W := Abs( W );
                End;
             {$EndIf} {VFP}
             {$EndIf} {FPA}
            End;
          8:
            Begin
             {$IfDef FPA}
{Untested alpha code}
              Asm
                LdR R0, Vector
                LdFD F0, [ R0, Vector_3D_Type.X ]
                AbsD F1, F0
                StFD F1, [ R0, Vector_3D_Type.X ]
                LdFD F0, [ R0, Vector_3D_Type.Y ]
                AbsD F1, F0
                StFD F1, [ R0, Vector_3D_Type.Y ]
                LdFD F0, [ R0, Vector_3D_Type.Z ]
                AbsD F1, F0
                StFD F1, [ R0, Vector_3D_Type.Z ]
                LdFD F0, [ R0, Vector_3D_Type.W ]
                AbsD F1, F0
                StFD F1, [ R0, Vector_3D_Type.W ]
              End [ 'R0', 'F0', 'F1' ];
             {$Else}
             {$IfDef VFP}
              Asm
                LdR R0, Vector
                FLdD D0, [ R0, Vector_3D_Type.X ]
                FLdD D1, [ R0, Vector_3D_Type.Y ]
                FLdD D2, [ R0, Vector_3D_Type.Z ]
                FLdD D3, [ R0, Vector_3D_Type.W ]
                FAbsD D0, D0
                FAbsD D1, D1
                FAbsD D2, D2
                FAbsD D3, D3
                FStD D0, [ R0, Vector_3D_Type.X ]
                FStD D1, [ R0, Vector_3D_Type.Y ]
                FStD D2, [ R0, Vector_3D_Type.Z ]
                FStD D3, [ R0, Vector_3D_Type.W ]
              End [ 'R0', 'D0', 'D1', 'D2', 'D3' ];
             {$Else}
              With Vector do
                Begin
                  X := Abs( X );
                  Y := Abs( Y );
                  Z := Abs( Z );
                  W := Abs( W );
                End;
             {$EndIf} {VFP}
             {$EndIf} {FPA}
            End;
          else
            With Vector do
              Begin
                X := Abs( X );
                Y := Abs( Y );
                Z := Abs( Z );
                W := Abs( W );
              End;
        End; {Case}
       {$Else}
       {$IfDef Arm64}
        Case SizeOf( My_Real_Type ) of
          4:
            Asm
              LdR X0, Vector
              LdP S0, S1, [ X0, Vector_3D_Type.X ]
              LdP S2, S3, [ X0, Vector_3D_Type.Z ]
              FAbs S0, S0
              FAbs S1, S1
              FAbs S2, S2
              FAbs S3, S3
              StP S0, S1, [ X0, Vector_3D_Type.X ]
              StP S2, S3, [ X0, Vector_3D_Type.Z ]
            End [ 'X0', 'S0', 'S1', 'S2', 'S3' ];
          8:
            Asm
              LdR X0, Vector
              LdP D0, D1, [ X0, Vector_3D_Type.X ]
              LdP D2, D3, [ X0, Vector_3D_Type.Z ]
              FAbs D0, D0
              FAbs D1, D1
              FAbs D2, D2
              FAbs D3, D3
              StP D0, D1, [ X0, Vector_3D_Type.X ]
              StP D2, D3, [ X0, Vector_3D_Type.Z ]
            End [ 'X0', 'D0', 'D1', 'D2', 'D3' ];
          else
            With Vector do
              Begin
                X := Abs( X );
                Y := Abs( Y );
                Z := Abs( Z );
                W := Abs( W );
              End;
        End; {Case}
       {$Else}
        With Vector do
          Begin
            X := Abs( X );
            Y := Abs( Y );
            Z := Abs( Z );
            W := Abs( W );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX single precision version of absolute value *) {AVX=1}
    Procedure Absolute_Value_AVX_Single( Var Vector: Vector_3D_Type ); Far;
      Const
        Title = 'Absolute_Value_AVX_Single';
        Fast_Offset = Pred( SizeOf( My_Real_Type ) );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Vector
          Mov EAx, $7FFFFFFF
          MovUPS Xmm1, [ R8 ]
          MovD Xmm0, EAx
          ShufPS Xmm0, Xmm0, 0
          AndPS Xmm1, Xmm0
          MovUPS [ R8 ], Xmm1
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EDi, Vector
          FLd dword ptr [ EDi ].Vector_3D_Type.X
          FAbs
          FStP dword ptr [ EDi ].Vector_3D_Type.X
          FLd dword ptr [ EDi ].Vector_3D_Type.Y
          FAbs
          FStP dword ptr [ EDi ].Vector_3D_Type.Y
          FLd dword ptr [ EDi ].Vector_3D_Type.Z
          FAbs
          FStP dword ptr [ EDi ].Vector_3D_Type.Z
          FLd dword ptr [ EDi ].Vector_3D_Type.W
          FAbs
          FStP dword ptr [ EDi ].Vector_3D_Type.W
          FWait
        End;
       {$Else}
        Asm
          Push EDi
          Mov EDi, Vector
         {$IfDef Faster}
          Mov Al, $7F
          Add EDi, Fast_Offset  { This tweak targets the MSB }
          And byte ptr [ EDi ].Vector_3D_Type.X, Al
          And byte ptr [ EDi ].Vector_3D_Type.Y, Al
          And byte ptr [ EDi ].Vector_3D_Type.Z, Al
          And byte ptr [ EDi ].Vector_3d_Type.W, Al
         {$Else}
          FLd [ EDi ].Vector_3D_Type.X
          FAbs
          FStP [ EDi ].Vector_3D_Type.X
          FLd [ EDi ].Vector_3D_Type.Y
          FAbs
          FStP [ EDi ].Vector_3D_Type.Y
          FLd [ EDi ].Vector_3D_Type.Z
          FAbs
          FStP [ EDi ].Vector_3D_Type.Z
          FLd [ EDi ].Vector_3D_Type.W
          FAbs
          FStP [ EDi ].Vector_3D_Type.W
         {$EndIf} {Faster}
          Pop EDi
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of absolute value *) {AVX=1}
    Procedure Absolute_Value_AVX_Double( Var Vector: Vector_3D_Type ); Far;
      Const
        Title = 'Absolute_Value_AVX_Double';
        Fast_Offset = Pred( SizeOf( My_Real_Type ) );
     {$IfDef AMD64}
      Var
        SignMask: Double;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Vector
          Mov Al, $7F
          Add R8, Fast_Offset  { This tweak targets the MSB }
          And byte ptr [ R8 ].Vector_3D_Type.X, Al
          And byte ptr [ R8 ].Vector_3D_Type.Y, Al
          And byte ptr [ R8 ].Vector_3D_Type.Z, Al
          And byte ptr [ R8 ].Vector_3d_Type.W, Al
        End [ 'RAx', 'R8' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EDi, Vector
          FLd qword ptr [ EDi ].Vector_3D_Type.X
          FAbs
          FStP qword ptr [ EDi ].Vector_3D_Type.X
          FLd qword ptr [ EDi ].Vector_3D_Type.Y
          FAbs
          FStP qword ptr [ EDi ].Vector_3D_Type.Y
          FLd qword ptr [ EDi ].Vector_3D_Type.Z
          FAbs
          FStP qword ptr [ EDi ].Vector_3D_Type.Z
          FLd qword ptr [ EDi ].Vector_3D_Type.W
          FAbs
          FStP qword ptr [ EDi ].Vector_3D_Type.W
          FWait
        End;
       {$Else}
        Asm
          Push EDi
          Mov EDi, Vector
         {$IfDef Faster}
         { This method is fastest }
          Mov Al, $7F
          Add EDi, Fast_Offset  { This tweak targets the MSB }
          And byte ptr [ EDi ].Vector_3D_Type.X, Al
          And byte ptr [ EDi ].Vector_3D_Type.Y, Al
          And byte ptr [ EDi ].Vector_3D_Type.Z, Al
          And byte ptr [ EDi ].Vector_3d_Type.W, Al
         {$Else}
          FLd [ EDi ].Vector_3D_Type.X
          FAbs
          FStP [ EDi ].Vector_3D_Type.X
          FLd [ EDi ].Vector_3D_Type.Y
          FAbs
          FStP [ EDi ].Vector_3D_Type.Y
          FLd [ EDi ].Vector_3D_Type.Z
          FAbs
          FStP [ EDi ].Vector_3D_Type.Z
          FLd [ EDi ].Vector_3D_Type.W
          FAbs
          FStP [ EDi ].Vector_3D_Type.W
         {$EndIf}
          Pop EDi
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of absolute value *)
    Procedure Absolute_Value_VFP_Single( Var Vector: Vector_3D_Type ); Far;
      Const
        Title = 'Absolute_Value_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FAbsS S8, S8  (* This does all vector elements at once *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'D4', 'D5' ];
       {$Else}
        Vector := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of absolute value *)
    Procedure Absolute_Value_VFP_Double( Var Vector: Vector_3D_Type ); Far;
      Const
        Title = 'Absolute_Value_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FAbsD D4, D4  (* This does all vector elements at once *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Y ]
          FStD D6, [ R0, Vector_3D_Type.Z ]
          FStD D7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        Vector := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of absolute value *)
    Procedure Absolute_Value_Neon_Single( Var Vector: Vector_3D_Type ); Far;
      Const
        Title = 'Absolute_Value_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Vector
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VAbs.F32 Q0, Q0
          VSt1.32 Q0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F
          .Long 0xF3B90740
          .Long 0xF4000A8F
         {$EndIf}
        End [ 'R0', 'D0', 'D1' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          FAbs V0.4S, V0.4S
          St1 { V0.4S }, [ X0 ]
         {$Else}
          .Long 0x4C407800
          .Long 0x4EA0F800
          .Long 0x4C007800
         {$EndIf}
        End [ 'X0', 'Q0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of absolute value *)
    Procedure Absolute_Value_Neon_Double( Var Vector: Vector_3D_Type ); Far;
      Const
        Title = 'Absolute_Value_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          FAbs V0.2D, V0.2D
          FAbs V1.2D, V1.2D
          St1 { V0.2D, V1.2D }, [ X0 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4EE0F800  (* FAbs V0.2D,V0.2D *)
          .Long 0x4EE0F821  (* FAbs V1.2D,V1.2D *)
          .Long 0x4C00AC00  (* St1 {V0.2D,V1.2D},[X0] *)
         {$EndIf}
        End [ 'X0', 'Q0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Vector add.

    As previously defined.

***************************************)

   (* the normal verions of vector add *)
    Procedure Vector_Add_Normal( Var A, B, My_Result: Vector_3D_Type );
      Const
        Title = 'Vector_Add_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With My_Result do
          Begin
            X := A.X + B.X;
            Y := A.Y + B.Y;
            Z := A.Z + B.Z;
            W := A.W + B.W;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Vector Add *)
    Procedure Vector_Add_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FAddP
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FAddP
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FAddP
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.W
        FLd dword ptr [ EDi ].Vector_3D_Type.W
        FAddP
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FAdd dword ptr [ EDi ].Vector_3D_Type.X
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FAdd dword ptr [ EDi ].Vector_3D_Type.Y
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FAdd dword ptr [ EDi ].Vector_3D_Type.Z
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.W
        FAdd dword ptr [ EDi ].Vector_3D_Type.W
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FAdd dword ptr [ Es:Di ].Vector_3D_Type.X
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FAdd dword ptr [ Es:Di ].Vector_3D_Type.Y
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FAdd dword ptr [ Es:Di ].Vector_3D_Type.Z
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.W
        FAdd dword ptr [ Es:Di ].Vector_3D_Type.W
        LEs Di, My_Result
        Pop Ds
        FStP dword ptr [ Es:Di ].Vector_3D_Type.W
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP dword ptr [ Es:Di ].Vector_3D_Type.X
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
          Mov RAx, My_Result
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FAdd dword ptr [ RBx ].Vector_3D_Type.X
          FStP dword ptr [ RAx ].Vector_3D_Type.X
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FAdd dword ptr [ RBx ].Vector_3D_Type.Y
          FStP dword ptr [ RAx ].Vector_3D_Type.Y
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FAdd dword ptr [ RBx ].Vector_3D_Type.Z
          FStP dword ptr [ RAx ].Vector_3D_Type.Z
          FLd dword ptr [ RSi ].Vector_3D_Type.W
          FAdd dword ptr [ RBx ].Vector_3D_Type.W
          FStP dword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.X ]
          AdFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Y ]
          StFS F2, [ R2, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.Y ]
          AdFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Z ]
          StFS F2, [ R2, Vector_3D_Type.Y ]
          LdFS F1, [ R1, Vector_3D_Type.Z ]
          AdFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.W ]
          StFS F2, [ R2, Vector_3D_Type.Z ]
          LdFS F1, [ R1, Vector_3D_Type.W ]
          AdFS F2, F0, F1
          StFS F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          FLdD D2, [ R1, Vector_3D_Type.X ]
          FLdD D3, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FAddS S0, S0, S4
          FAddS S1, S1, S5
          FAddS S2, S2, S6
          FAddS S3, S3, S7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X + B.X;
            Y := A.Y + B.Y;
            Z := A.Z + B.Z;
            W := A.W + B.W;
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X3, My_Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          LdP S6, S7, [ X1, Vector_3D_Type.Z ]
          FAdd S0, S0, S4
          FAdd S1, S1, S5
          FAdd S2, S2, S6
          FAdd S3, S3, S7
          StP S0, S1, [ X3, Vector_3D_Type.X ]
          StP S2, S3, [ X3, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X3', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X + B.X;
            Y := A.Y + B.Y;
            Z := A.Z + B.Z;
            W := A.W + B.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version of Vector Add *)
    Procedure Vector_Add_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FAddP
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FAddP
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FAddP
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.W
        FLd qword ptr [ EDi ].Vector_3D_Type.W
        FAddP
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FAdd qword ptr [ EDi ].Vector_3D_Type.X
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FAdd qword ptr [ EDi ].Vector_3D_Type.Y
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FAdd qword ptr [ EDi ].Vector_3D_Type.Z
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.W
        FAdd qword ptr [ EDi ].Vector_3D_Type.W
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FAdd qword ptr [ Es:Di ].Vector_3D_Type.X
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FAdd qword ptr [ Es:Di ].Vector_3D_Type.Y
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FAdd qword ptr [ Es:Di ].Vector_3D_Type.Z
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.W
        FAdd qword ptr [ Es:Di ].Vector_3D_Type.W
        LEs Di, My_Result
        Pop Ds
        FStP qword ptr [ Es:Di ].Vector_3D_Type.W
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP qword ptr [ Es:Di ].Vector_3D_Type.X
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_Double starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
          Mov RAx, My_Result
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FAdd qword ptr [ RBx ].Vector_3D_Type.X
          FStP qword ptr [ RAx ].Vector_3D_Type.X
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FAdd qword ptr [ RBx ].Vector_3D_Type.Y
          FStP qword ptr [ RAx ].Vector_3D_Type.Y
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FAdd qword ptr [ RBx ].Vector_3D_Type.Z
          FStP qword ptr [ RAx ].Vector_3D_Type.Z
          FLd qword ptr [ RSi ].Vector_3D_Type.W
          FAdd qword ptr [ RBx ].Vector_3D_Type.W
          FStP qword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.X ]
          AdFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Y ]
          StFD F2, [ R2, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.Y ]
          AdFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Z ]
          StFD F2, [ R2, Vector_3D_Type.Y ]
          LdFD F1, [ R1, Vector_3D_Type.Z ]
          AdFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.W ]
          StFD F2, [ R2, Vector_3D_Type.Z ]
          LdFD F1, [ R1, Vector_3D_Type.W ]
          AdFD F2, F0, F1
          StFD F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          FLdD D4, [ R1, Vector_3D_Type.X ]
          FLdD D5, [ R1, Vector_3D_Type.Y ]
          FLdD D6, [ R1, Vector_3D_Type.Z ]
          FLdD D7, [ R1, Vector_3D_Type.W ]
          LdR R0, My_Result
          FAddD D0, D0, D4
          FAddD D1, D1, D5
          FAddD D2, D2, D6
          FAddD D3, D3, D7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Y ]
          FStD D2, [ R0, Vector_3D_Type.Z ]
          FStD D3, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X + B.X;
            Y := A.Y + B.Y;
            Z := A.Z + B.Z;
            W := A.W + B.W;
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X3, My_Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D4, D5, [ X1, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          LdP D6, D7, [ X1, Vector_3D_Type.Z ]
          FAdd D0, D0, D4
          FAdd D1, D1, D5
          FAdd D2, D2, D6
          FAdd D3, D3, D7
          StP D0, D1, [ X3, Vector_3D_Type.X ]
          StP D2, D3, [ X3, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X3', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X + B.X;
            Y := A.Y + B.Y;
            Z := A.Z + B.Z;
            W := A.W + B.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_Double finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Vector Add *)
    Procedure Vector_Add_Extended( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FLd tbyte ptr [ EDi ].Vector_3D_Type.W
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FLd tbyte ptr [ EDi ].Vector_3D_Type.W
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.W
        FAddP
        LEs Di, My_Result
        Pop Ds
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
          Mov RAx, My_Result
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FAddP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FAddP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FAddP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.W
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FAddP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)', 'St(2)' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X + B.X;
            Y := A.Y + B.Y;
            Z := A.Z + B.Z;
            W := A.W + B.W;
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version of Vector Add *)
    Procedure Vector_Add_3DNow_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EDi, A
        Mov ESi, B
        Mov EAx, My_Result
        Db $0F, $6F, $07          { MovQ MM0,[EDi].Vector_3D_Type.X }
        Db $0F, $6F, $4F, 8       { MovQ MM1,[EDi].Vector_3D_Type.Z }
        Db $0F, $0F, $06, $9E     { PFADD MM0,[ESi].Vector_3D_Type.X }
        Db $0F, $0F, $4E, 8, $9E  { PFADD MM1,[ESi].Vector_3D_Type.Z }
        Db $0F, $7F, $00          { MovQ [EAx].Vector_3D_Type.X,MM0 }
        Db $0F, $7F, $48, 8       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
        Dw $0E0F
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EDi
          Push ESi
          Mov EDi, A
          Mov ESi, B
          Mov EAx, My_Result
          Db $0F, $6F, $07          { MovQ MM0,[EDi].Vector_3D_Type.X }
          Db $0F, $6F, $4F, 8       { MovQ MM1,[EDi].Vector_3D_Type.Z }
          Db $0F, $0F, $06, $9E     { PFADD MM0,[ESi].Vector_3D_Type.X }
          Db $0F, $0F, $4E, 8, $9E  { PFADD MM1,[ESi].Vector_3D_Type.Z }
          Db $0F, $7F, $00          { MovQ [EAx].Vector_3D_Type.X,MM0 }
          Db $0F, $7F, $48, 8       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
          Dw FEMMS
          Pop ESi
          Pop EDi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_3DNow_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          MovQ MM0, [ RAx ].Vector_3D_Type.X
          MovQ MM1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, B
          PFADD MM0, [ RAx ].Vector_3D_Type.X
          PFADD MM1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          MovQ [ RAx ].Vector_3D_Type.X, MM0
          MovQ [ RAx ].Vector_3D_Type.Z, MM1
          FEMMS
        End [ 'RAx', 'MM0', 'MM1' ];
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Add_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}

   (* The SSE single precision version of Vector Add *)  {SSE=2}
    Procedure Vector_Add_SSE_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Add_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov R8, B
          MovUPS Xmm0, [ RAx ]
          MovUPS Xmm1, [ R8 ]
          Mov RAx, My_Result
          AddPS Xmm0, Xmm1
          MovUPS [ RAx ], Xmm0
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ EAx ]
          Mov EAx, B
          MovUPS Xmm1, [ EAx ]
          Mov EAx, My_Result
          AddPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          Db $0F, $10, $00   { MovUPS Xmm0,[EAx] }
          Mov EAx, B
          Db $0F, $10, $08   { MovUPS Xmm1,[EAx] }
          Mov EAx, My_Result
          Db $0F, $58, $C1   { AddPS Xmm0,Xmm1 }
          Db $0F, $11, $00   { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Vector Add *)  {SSE=2}
    Procedure Vector_Add_SSE_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Add_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, B
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          AddPD Xmm0, Xmm2
          AddPD Xmm1, Xmm3
          MovUPD [ RAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ RAx ].Vector_3D_Type.Z, Xmm1
        End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.Z
          Mov EAx, B
          MovUPD Xmm2, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ EAx ].Vector_3D_Type.Z
          Mov EAx, My_Result
          AddPD Xmm0, Xmm2
          AddPD Xmm1, Xmm3
          MovUPD [ EAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm1
         {$Else}
          Db $66, $0F, $10, $00      { MovUPD Xmm0,[EAx] }
          Db $66, $0F, $10, $48, 16  { MovUPD Xmm1,[EAx+16 ] }
          Mov EAx, B
          Db $66, $0F, $10, $10      { MovUPD Xmm2,[EAx] }
          Db $66, $0F, $10, $58, 16  { MovUPD Xmm3,[EAx+16 ] }
          Mov EAx, My_Result
          Db $66, $0F, $58, $C2      { AddPD Xmm0,Xmm2 }
          Db $66, $0F, $58, $CB      { AddPD Xmm1,Xmm3 }
          Db $66, $0F, $11, $00      { MovUPD [EAx], Xmm0 }
          Db $66, $0F, $11, $48, 16  { MovUPD [EAx+16],Xmm1 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of Vector Add *)  {AVX=1}
    Procedure Vector_Add_AVX_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Add_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, A
          Mov R9, B
          Mov R10, My_Result
          VMovUPD Ymm0, [ R8 ]
          VMovUPD Ymm1, [ R9 ]
          VAddPD Ymm0, Ymm0, Ymm1
          VMovUPD [ R10 ], Ymm0
        End [ 'R8', 'R9', 'R10', 'Ymm0', 'Ymm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, B
          VMovUPD Ymm1, [ EAx ]
          Mov EAx, My_Result
          VAddPD Ymm0, Ymm0, Ymm1
          VMovUPD [ EAx ], Ymm0
         {$Else}
          Db $C5, $FD, $10, $00  { VMovUPD Ymm0,[EAx] }
          Mov EAx, B
          Db $C5, $FD, $10, $08  { VMovUPD Ymm1,[EAx] }
          Mov EAx, My_Result
          Db $C5, $FD, $58, $C1  { VAddPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $11, $00  { VMovUPD [EAx],Ymm0 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Vector Add *)
    Procedure Vector_Add_VFP_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Add_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FLdD D6, [ R1, Vector_3D_Type.X ]
          FLdD D7, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FAddS S8, S8, S12 (* adds coresponding vector elements together *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Vector Add *)
    Procedure Vector_Add_VFP_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Add_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FLdD D8, [ R1, Vector_3D_Type.X ]
          FLdD D9, [ R1, Vector_3D_Type.Y ]
          FLdD D10, [ R1, Vector_3D_Type.Z ]
          FLdD D11, [ R1, Vector_3D_Type.W ]
          LdR R0, My_Result
          FAddD D4, D4, D8 (* adds coresponding vector elements together *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Y ]
          FStD D6, [ R0, Vector_3D_Type.Z ]
          FStD D7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10', 'D11' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Vector Add *)
    Procedure Vector_Add_Neon_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Add_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, A
          LdR R1, B
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VLd1.32 Q1, [ R1 ]
          LdR R0, My_Result
          VAdd.F32 Q0, Q0, Q1
          VSt1.32 Q0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F
          .Long 0xF4212A8F
          LdR R0, My_Result
          .Long 0xF2000D42
          .Long 0xF4000A8F
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          LdR X0, My_Result
          FAdd V0.4S, V0.4S, V1.4S
          St1 { V0.4S }, [ X0 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          LdR X0, My_Result
          .Long 0x4E21D400  (* FAdd V0.4S,V0.4S,V1.4S *)
          .Long 0x4C007800  (* St1 {V0.4S},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Vector Add *)
    Procedure Vector_Add_Neon_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Add_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D }, [ X1 ]
          LdR X0, My_Result
          FAdd V0.2D, V0.2D, V2.2D
          FAdd V1.2D, V1.2D, V3.2D
          St1 { V0.2D, V1.2D }, [ X0 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.2D,V3.2D},[X1] *)
          LdR X0, My_Result
          .Long 0x4E62D400  (* FAdd V0.2D,V0.2D,V2.2D *)
          .Long 0x4E63D421  (* FAdd V1.2D,V1.2D,V3.2D *)
          .Long 0x4C00AC00  (* St1 {V0.2D,V1.2D},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Vector Subtract.

    As previously defined.

***************************************)

   (* This normal version of Vector subtract *)
    Procedure Vector_Subtract_Normal( Var A, B, My_Result: Vector_3D_Type );
      Const
        Title = 'Vector_Subtract_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With My_Result do
          Begin
            X := A.X - B.X;
            Y := A.Y - B.Y;
            Z := A.Z - B.Z;
            W := A.W - B.W;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Vector Subtract *)
    Procedure Vector_Subtract_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.W
        FLd dword ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FSub dword ptr [ EDi ].Vector_3D_Type.X
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FSub dword ptr [ EDi ].Vector_3D_Type.Y
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FSub dword ptr [ EDi ].Vector_3D_Type.Z
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.W
        FSub dword ptr [ EDi ].Vector_3D_Type.W
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FSub dword ptr [ Es:Di ].Vector_3D_Type.X
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FSub dword ptr [ Es:Di ].Vector_3D_Type.Y
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FSub dword ptr [ Es:Di ].Vector_3D_Type.Z
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.W
        FSub dword ptr [ Es:Di ].Vector_3D_Type.W
        LEs Di, My_Result
        FStP dword ptr [ Es:Di ].Vector_3D_Type.W
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP dword ptr [ Es:Di ].Vector_3D_Type.X
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
          Mov RAx, My_Result
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FSub dword ptr [ RBx ].Vector_3D_Type.X
          FStP dword ptr [ RAx ].Vector_3D_Type.X
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FSub dword ptr [ RBx ].Vector_3D_Type.Y
          FStP dword ptr [ RAx ].Vector_3D_Type.Y
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FSub dword ptr [ RBx ].Vector_3D_Type.Z
          FStP dword ptr [ RAx ].Vector_3D_Type.Z
          FLd dword ptr [ RSi ].Vector_3D_Type.W
          FSub dword ptr [ RBx ].Vector_3D_Type.W
          FStP dword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)', 'St(2)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.X ]
          SuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Y ]
          StFS F2, [ R2, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.Y ]
          SuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Z ]
          StFS F2, [ R2, Vector_3D_Type.Y ]
          LdFS F1, [ R1, Vector_3D_Type.Z ]
          SuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.W ]
          StFS F2, [ R2, Vector_3D_Type.Z ]
          LdFS F1, [ R1, Vector_3D_Type.W ]
          SuFS F2, F0, F1
          StFS F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          FLdD D2, [ R1, Vector_3D_Type.X ]
          FLdD D3, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FSubS S0, S0, S4
          FSubS S1, S1, S5
          FSubS S2, S2, S6
          FSubS S3, S3, S7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X - B.X;
            Y := A.Y - B.Y;
            Z := A.Z - B.Z;
            W := A.W - B.W;
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X2, My_Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          LdP S6, S7, [ X1, Vector_3D_Type.Z ]
          FSub S0, S0, S4
          FSub S1, S1, S5
          FSub S2, S2, S6
          FSub S3, S3, S7
          StP S0, S1, [ X2, Vector_3D_Type.X ]
          StP S2, S3, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X - B.X;
            Y := A.Y - B.Y;
            Z := A.Z - B.Z;
            W := A.W - B.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version of Vector Subtract *)
    Procedure Vector_Subtract_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.W
        FLd qword ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FSub qword ptr [ EDi ].Vector_3D_Type.X
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FSub qword ptr [ EDi ].Vector_3D_Type.Y
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FSub qword ptr [ EDi ].Vector_3D_Type.Z
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.W
        FSub qword ptr [ EDi ].Vector_3D_Type.W
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FSub qword ptr [ Es:Di ].Vector_3D_Type.X
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FSub qword ptr [ Es:Di ].Vector_3D_Type.Y
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FSub qword ptr [ Es:Di ].Vector_3D_Type.Z
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.W
        FSub qword ptr [ Es:Di ].Vector_3D_Type.W
        LEs Di, My_Result
        FStP qword ptr [ Es:Di ].Vector_3D_Type.W
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP qword ptr [ Es:Di ].Vector_3D_Type.X
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_Double starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
          Mov RAx, My_Result
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FSub qword ptr [ RBx ].Vector_3D_Type.X
          FStP qword ptr [ RAx ].Vector_3D_Type.X
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FSub qword ptr [ RBx ].Vector_3D_Type.Y
          FStP qword ptr [ RAx ].Vector_3D_Type.Y
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FSub qword ptr [ RBx ].Vector_3D_Type.Z
          FStP qword ptr [ RAx ].Vector_3D_Type.Z
          FLd qword ptr [ RSi ].Vector_3D_Type.W
          FSub qword ptr [ RBx ].Vector_3D_Type.W
          FStP qword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.X ]
          SuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Y ]
          StFD F2, [ R2, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.Y ]
          SuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Z ]
          StFD F2, [ R2, Vector_3D_Type.Y ]
          LdFD F1, [ R1, Vector_3D_Type.Z ]
          SuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.W ]
          StFD F2, [ R2, Vector_3D_Type.Z ]
          LdFD F1, [ R1, Vector_3D_Type.W ]
          SuFD F2, F0, F1
          StFD F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          FLdD D4, [ R1, Vector_3D_Type.X ]
          FLdD D5, [ R1, Vector_3D_Type.Y ]
          FLdD D6, [ R1, Vector_3D_Type.Z ]
          FLdD D7, [ R1, Vector_3D_Type.W ]
          LdR R0, My_Result
          FSubD D0, D0, D4
          FSubD D1, D1, D5
          FSubD D2, D2, D6
          FSubD D3, D3, D7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Y ]
          FStD D2, [ R0, Vector_3D_Type.Z ]
          FStD D3, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X - B.X;
            Y := A.Y - B.Y;
            Z := A.Z - B.Z;
            W := A.W - B.W;
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X2, My_Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D4, D5, [ X1, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          LdP D6, D7, [ X1, Vector_3D_Type.Z ]
          FSub D0, D0, D4
          FSub D1, D1, D5
          FSub D2, D2, D6
          FSub D3, D3, D7
          StP D0, D1, [ X2, Vector_3D_Type.X ]
          StP D2, D3, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X - B.X;
            Y := A.Y - B.Y;
            Z := A.Z - B.Z;
            W := A.W - B.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_Double finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Vector Subtract *)
    Procedure Vector_Subtract_Extended( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FLd tbyte ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FLd tbyte ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FSubP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FSubP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FSubP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.W
        FSubP
        LEs Di, My_Result
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
          Mov RAx, My_Result
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.W
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)', 'St(2)' ];
       {$Else}
        With My_Result do
          Begin
            X := A.X - B.X;
            Y := A.Y - B.Y;
            Z := A.Z - B.Z;
            W := A.W - B.W;
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precious version of Vector Subtract *)
    Procedure Vector_Subtract_3DNow_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, A
        Mov EDi, B
        Mov EAx, My_Result
        Db $0F, $6F, $06          { MovQ MM0,[ESi].Vector_3D_Type.X }
        Db $0F, $6F, $4E, 8       { MovQ MM1,[ESi].Vector_3D_Type.Z }
        Db $0F, $0F, $07, $9A     { PFSub MM0,[EDi].Vector_3D_Type.X }
        Db $0F, $0F, $4F, 8, $9A  { PFSub MM1,[EDi].Vector_3D_Type.Z }
        Db $0F, $7F, $00          { MovQ [EAx].Vector_3D_Type.X,MM0 }
        Db $0F, $7F, $48, 8       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
        Dw $0E0F
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
          Mov ESi, A
          Mov EDi, B
          Mov EAx, My_Result
          Db $0F, $6F, $06          { MovQ MM0,[ESi].Vector_3D_Type.X }
          Db $0F, $6F, $4E, 8       { MovQ MM1,[ESi].Vector_3D_Type.Z }
          Db $0F, $0F, $07, $9A     { PFSub MM0,[EDi].Vector_3D_Type.X }
          Db $0F, $0F, $4F, 8, $9A  { PFSub MM1,[EDi].Vector_3D_Type.Z }
          Db $0F, $7F, $00          { MovQ [EAx].Vector_3D_Type.X,MM0 }
          Db $0F, $7F, $48, 8       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
          Dw FEMMS
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_3DNow_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          MovQ MM0, [ RAx ].Vector_3D_Type.X
          MovQ MM1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, B
          PFSub MM0, [ RAx ].Vector_3D_Type.X
          PFSub MM1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          MovQ [ RAx ].Vector_3D_Type.X, MM0
          MovQ [ RAx ].Vector_3D_Type.Z, MM1
          FEMMS
        End [ 'RAx', 'MM0', 'MM1' ];
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIF}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Subtract_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}

   (* The SSE single precision version of Vector Subtract *)  {SSE=1}
    Procedure Vector_Subtract_SSE_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Subtract_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov R8, B
          MovUPS Xmm0, [ RAx ]
          MovUPS Xmm1, [ R8 ]
          Mov RAx, My_Result
          SubPS Xmm0, Xmm1
          MovUPS [ RAx ], Xmm0
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ EAx ]
          Mov EAx, B
          MovUPS Xmm1, [ EAx ]
          Mov EAx, My_Result
          SubPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          Db $0F, $10, $00  { MovUPS Xmm0,[EAx] }
          Mov EAx, B
          Db $0F, $10, $08  { MovUPS Xmm1,[EAx] }
          Mov EAx, My_Result
          Db $0F, $5C, $C1  { SubPS Xmm0,Xmm1 }
          Db $0F, $11, $00  { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Vector Subtract *)  {SSE=2}
    Procedure Vector_Subtract_SSE_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Subtract_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, B
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          SubPD Xmm0, Xmm2
          SubPD Xmm1, Xmm3
          MovUPD [ RAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ RAx ].Vector_3D_Type.Z, Xmm1
        End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.Z
          Mov EAx, B
          MovUPD Xmm2, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ EAx ].Vector_3D_Type.Z
          Mov EAx, My_Result
          SubPD Xmm0, Xmm2
          SubPD Xmm1, Xmm3
          MovUPD [ EAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm1
         {$Else}
          Db $66, $0F, $10, $00      { MovUPD Xmm0,[EAx] }
          Db $66, $0F, $10, $48, 16  { MovUPD Xmm1,[EAx+16] }
          Mov EAx, B
          Db $66, $0F, $10, $10      { MovUPD Xmm2,[EAx] }
          Db $66, $0F, $10, $58, 16  { MovUPD Xmm3,[EAx+16] }
          Mov EAx, My_Result
          Db $66, $0F, $5C, $C2      { SubPD Xmm0,Xmm2 }
          Db $66, $0F, $5C, $CB      { SubPD Xmm1,Xmm3 }
          Db $66, $0F, $11, $00      { MovUPD [EAx],Xmm0 }
          Db $66, $0F, $11, $48, 16  { MovUPD [EAx+16],Xmm1 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of Vector Subtract *)  {AVX=1}
    Procedure Vector_Subtract_AVX_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Subtract_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, A
          Mov R9, B
          Mov R10, My_Result
          VMovUPD Ymm0, [ R8 ]
          VMovUPD Ymm1, [ R9 ]
          VSubPD Ymm0, Ymm0, Ymm1
          VMovUPD [ R10 ], Ymm0
        End [ 'R8', 'R9', 'R10', 'Ymm0', 'Ymm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, B
          VMovUPD Ymm1, [ EAx ]
          Mov EAx, My_Result
          VSubPD Ymm0, Ymm0, Ymm1
          VMovUPD [ EAx ], Ymm0
         {$Else}
          Db $C5, $FD, $10, $00  { VMovUPD Ymm0,[EAx] }
          Mov EAx, B
          Db $C5, $FD, $10, $08  { VMovUPD Ymm1,[EAx] }
          Mov EAx, My_Result
          Db $C5, $FD, $5C, $C1  { VSubPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $11, $00  { VMovUPD [EAx],Ymm0 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Vector Subtract *)
    Procedure Vector_Subtract_VFP_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Subtract_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FLdD D6, [ R1, Vector_3D_Type.X ]
          FLdD D7, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FSubS S8, S8, S12 (* This subtracts all vector elements *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Vector Subtract *)
    Procedure Vector_Subtract_VFP_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Subtract_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FLdD D8, [ R1, Vector_3D_Type.X ]
          FLdD D9, [ R1, Vector_3D_Type.Y ]
          FLdD D10, [ R1, Vector_3D_Type.Z ]
          FLdD D11, [ R1, Vector_3D_Type.W ]
          LdR R0, My_Result
          FSubD D4, D4, D8 (* This subtracts all vector elements *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Y ]
          FStD D6, [ R0, Vector_3D_Type.Z ]
          FStD D7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10', 'D11' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Vector Subtract *)
    Procedure Vector_Subtract_Neon_Single( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Subtract_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, A
          LdR R1, B
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VLd1.32 Q1, [ R1 ]
          LdR R0, My_Result
          VSub.F32 Q0, Q0, Q1
          VSt1.32 Q0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F
          .Long 0xF4212A8F
          LdR R0, My_Result
          .Long 0xF2200D42
          .Long 0xF4000A8F
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          LdR X0, My_Result
          FSub V0.4S, V0.4S, V1.4S
          St1 { V0.4S }, [ X0 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          LdR X0, My_Result
          .Long 0x4EA1D400  (* FSub V0.4S,V0.4S,V1.4S *)
          .Long 0x4C007800  (* St1 {V0.4S},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Vector Subtract *)
    Procedure Vector_Subtract_Neon_Double( Var A, B, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Subtract_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D }, [ X1 ]
          LdR X0, My_Result
          FSub V0.2D, V0.2D, V2.2D
          FSub V1.2D, V1.2D, V3.2D
          St1 { V0.2D, V1.2D }, [ X0 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.2D,V3.2D},[X1] *)
          LdR X0, My_Result
          .Long 0x4EE2D400  (* FSub V0.2D,V0.2D,V2.2D *)
          .Long 0x4EE3D421  (* FSub V1.2D,V1.2D,V3.2D *)
          .Long 0x4C00AC00  (* St1 {V0.2D,V1.2D},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Make vector.

    As previously defined.

***************************************)

   (* The normal version of make vector *)
    Procedure Make_Vector_Normal( Var Init, Term, My_Result: Vector_3D_Type );
      Const
        Title = 'Make_Vector_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result.X := Term.X - Init.X;
        My_Result.Y := Term.Y - Init.Y;
        My_Result.Z := Term.Z - Init.Z;
        My_Result.W := Term.W - Init.W;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version for Make Vector *)
    Procedure Make_Vector_Single( Var Init, Term, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, Term
        Mov EDi, Init
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.W
        FLd dword ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, Term
        Mov EDi, Init
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FSub dword ptr [ EDi ].Vector_3D_Type.X
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FSub dword ptr [ EDi ].Vector_3D_Type.Y
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FSub dword ptr [ EDi ].Vector_3D_Type.Z
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.W
        FSub dword ptr [ EDi ].Vector_3D_Type.W
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Term
        LEs Di, Init
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FSub dword ptr [ Es:Di ].Vector_3D_Type.X
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FSub dword ptr [ Es:Di ].Vector_3D_Type.Y
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FSub dword ptr [ Es:Di ].Vector_3D_Type.Z
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.W
        FSub dword ptr [ Es:Di ].Vector_3D_Type.W
        LEs Di, My_Result
        Pop Ds
        FStP dword ptr [ Es:Di ].Vector_3D_Type.W
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP dword ptr [ Es:Di ].Vector_3D_Type.X
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Term
          Mov RBx, Init
          Mov RAx, My_Result
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FSub dword ptr [ RBx ].Vector_3D_Type.X
          FStP dword ptr [ RAx ].Vector_3D_Type.X
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FSub dword ptr [ RBx ].Vector_3D_Type.Y
          FStP dword ptr [ RAx ].Vector_3D_Type.Y
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FSub dword ptr [ RBx ].Vector_3D_Type.Z
          FStP dword ptr [ RAx ].Vector_3D_Type.Z
          FLd dword ptr [ RSi ].Vector_3D_Type.W
          FSub dword ptr [ RBx ].Vector_3D_Type.W
          FStP dword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Term
          LdR R1, Init
          LdR R2, My_Result
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.X ]
          SuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Y ]
          StFS F2, [ R2, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.Y ]
          SuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Z ]
          StFS F2, [ R2, Vector_3D_Type.Y ]
          LdFS F1, [ R1, Vector_3D_Type.Z ]
          SuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.W ]
          StFS F2, [ R2, Vector_3D_Type.Z ]
          LdFS F1, [ R1, Vector_3D_Type.W ]
          SuFS F2, F0, F1
          StFS F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Term
          LdR R1, Init
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          FLdD D2, [ R1, Vector_3D_Type.X ]
          FLdD D3, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FSubS S0, S0, S4
          FSubS S1, S1, S5
          FSubS S2, S2, S6
          FSubS S3, S3, S7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        My_Result.X := Term.X - Init.X;
        My_Result.Y := Term.Y - Init.Y;
        My_Result.Z := Term.Z - Init.Z;
        My_Result.W := Term.W - Init.W;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Term
          LdR X1, Init
          LdR X2, My_Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          LdP S6, S7, [ X1, Vector_3D_Type.Z ]
          FSub S0, S0, S4
          FSub S1, S1, S5
          FSub S2, S2, S6
          FSub S3, S3, S7
          StP S0, S1, [ X2, Vector_3D_Type.X ]
          StP S2, S3, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
       {$Else}
        My_Result.X := Term.X - Init.X;
        My_Result.Y := Term.Y - Init.Y;
        My_Result.Z := Term.Z - Init.Z;
        My_Result.W := Term.W - Init.W;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version for Make Vector *)
    Procedure Make_Vector_Double( Var Init, Term, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, Term
        Mov EDi, Init
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.W
        FLd qword ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, Term
        Mov EDi, Init
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FSub qword ptr [ EDi ].Vector_3D_Type.X
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FSub qword ptr [ EDi ].Vector_3D_Type.Y
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FSub qword ptr [ EDi ].Vector_3D_Type.Z
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.W
        FSub qword ptr [ EDi ].Vector_3D_Type.W
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Term
        LEs Di, Init
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FSub qword ptr [ Es:Di ].Vector_3D_Type.X
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FSub qword ptr [ Es:Di ].Vector_3D_Type.Y
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FSub qword ptr [ Es:Di ].Vector_3D_Type.Z
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.W
        FSub qword ptr [ Es:Di ].Vector_3D_Type.W
        LEs Di, My_Result
        Pop Ds
        FStP qword ptr [ Es:Di ].Vector_3D_Type.W
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP qword ptr [ Es:Di ].Vector_3D_Type.X
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_Double starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Term
          Mov RBx, Init
          Mov RAx, My_Result
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FSub qword ptr [ RBx ].Vector_3D_Type.X
          FStP qword ptr [ RAx ].Vector_3D_Type.X
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FSub qword ptr [ RBx ].Vector_3D_Type.Y
          FStP qword ptr [ RAx ].Vector_3D_Type.Y
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FSub qword ptr [ RBx ].Vector_3D_Type.Z
          FStP qword ptr [ RAx ].Vector_3D_Type.Z
          FLd qword ptr [ RSi ].Vector_3D_Type.W
          FSub qword ptr [ RBx ].Vector_3D_Type.W
          FStP qword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Term
          LdR R1, Init
          LdR R2, My_Result
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.X ]
          SuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Y ]
          StFD F2, [ R2, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.Y ]
          SuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Z ]
          StFD F2, [ R2, Vector_3D_Type.Y ]
          LdFD F1, [ R1, Vector_3D_Type.Z ]
          SuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.W ]
          StFD F2, [ R2, Vector_3D_Type.Z ]
          LdFD F1, [ R1, Vector_3D_Type.W ]
          SuFD F2, F0, F1
          StFD F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Term
          LdR R1, Init
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          FLdD D4, [ R1, Vector_3D_Type.X ]
          FLdD D5, [ R1, Vector_3D_Type.Y ]
          FLdD D6, [ R1, Vector_3D_Type.Z ]
          FLdD D7, [ R1, Vector_3D_Type.W ]
          LdR R0, My_Result
          FSubD D0, D0, D4
          FSubD D1, D1, D5
          FSubD D2, D2, D6
          FSubD D3, D3, D7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Y ]
          FStD D2, [ R0, Vector_3D_Type.Z ]
          FStD D3, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        My_Result.X := Term.X - Init.X;
        My_Result.Y := Term.Y - Init.Y;
        My_Result.Z := Term.Z - Init.Z;
        My_Result.W := Term.W - Init.W;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Term
          LdR X1, Init
          LdR X2, My_Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D4, D5, [ X1, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          LdP D6, D7, [ X1, Vector_3D_Type.Z ]
          FSub D0, D0, D4
          FSub D1, D1, D5
          FSub D2, D2, D6
          FSub D3, D3, D7
          StP D0, D1, [ X2, Vector_3D_Type.X ]
          StP D2, D3, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        My_Result.X := Term.X - Init.X;
        My_Result.Y := Term.Y - Init.Y;
        My_Result.Z := Term.Z - Init.Z;
        My_Result.W := Term.W - Init.W;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_Double finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version for Make Vector *)
    Procedure Make_Vector_Extended( Var Init, Term, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, Term
        Mov EDi, Init
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FLd tbyte ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, Term
        Mov EDi, Init
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FLd tbyte ptr [ EDi ].Vector_3D_Type.W
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Term
        LEs Di, Init
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FSubP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FSubP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FSubP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.W
        FSubP
        LEs Di, My_Result
        Pop Ds
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Term
          Mov RBx, Init
          Mov RAx, My_Result
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.W
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FSubP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)', 'St(2)' ];
       {$Else}
        My_Result.X := Term.X - Init.X;
        My_Result.Y := Term.Y - Init.Y;
        My_Result.Z := Term.Z - Init.Z;
        My_Result.W := Term.W - Init.W;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version for Make Vector *)
    Procedure Make_Vector_3DNow_Single( Var Init, Term, My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Term
        Mov EDi, Init
        Mov EAx, My_Result
        Db $0F, $6F, $06          { MovQ MM0,[ ESi] }
        Db $0F, $6F, $4E, 8       { MovQ MM1,[ ESi].Vector_3D_Type.Z }
        Db $0F, $0F, $07, $9A     { PFSub MM0,[EDi] }
        Db $0F, $0F, $4F, 8, $9A  { PFSub MM1,[EDi].Vector_3D_Type.Z }
        Db $0F, $7F, $00          { MovQ [EAx],MM0 }
        Db $0F, $7F, $48, 8       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
        Dw $0E0F
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
          Mov ESi, Term
          Mov EDi, Init
          Mov EAx, My_Result
          Db $0F, $6F, $06          { MovQ MM0,[ ESi] }
          Db $0F, $6F, $4E, 8       { MovQ MM1,[ ESi].Vector_3D_Type.Z }
          Db $0F, $0F, $07, $9A     { PFSub MM0,[ EDi] }
          Db $0F, $0F, $4F, 8, $9A  { PFSub MM1,[ EDi].Vector_3D_Type.Z }
          Db $0F, $7F, $00          { MovQ [EAx], MM0 }
          Db $0F, $7F, $48, 8       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
          Dw FEMMS
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_3DNow_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Term
          Mov RAx, Init
          MovQ MM0, [ RSi ].Vector_3D_Type.X
          MovQ MM1, [ RSi ].Vector_3D_Type.Z
          Mov RSi, My_Result
          PFSub MM0, [ RAx ].Vector_3D_Type.X
          PFSub MM1, [ RAx ].Vector_3D_Type.Z
          MovQ [ RSi ].Vector_3D_Type.X, MM0
          MovQ [ RSi ].Vector_3D_Type.Z, MM1
          FEMMS
        End [ 'RAx', 'RSi', 'MM0', 'MM1' ];
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Make_Vector_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}

   (* The SSE single precision version of Make Vector *)  {SSE=1}
    Procedure Make_Vector_SSE_Single( Var Init, Term, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Make_Vector_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Term
          Mov R8, Init
          MovUPS Xmm0, [ RAx ]
          MovUPS Xmm1, [ R8 ]
          Mov RAx, My_Result
          SubPS Xmm0, Xmm1
          MovUPS [ RAx ], Xmm0
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Term
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ EAx ]
          Mov EAx, Init
          MovUPS Xmm1, [ EAx ]
          Mov EAx, My_Result
          SubPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          Db $0F, $10, $00   { MovUPS Xmm0,[EAx] }
          Mov EAx, Init
          Db $0F, $10, $08   { MovUPS Xmm1,[EAx] }
          Mov EAx, My_Result
          Db $0F, $5C, $C1   { SubPS Xmm0,Xmm1 }
          Db $0F, $11, $00   { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Make Vector *)  {SSE=2}
    Procedure Make_Vector_SSE_Double( Var Init, Term, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Make_Vector_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Term
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.Z
          Mov RAx, Init
          MovUPD Xmm1, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          SubPD Xmm0, Xmm1
          SubPD Xmm2, Xmm3
          MovUPD [ RAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ RAx ].Vector_3D_Type.Z, Xmm2
        End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Term
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ]
          MovUPD Xmm2, [ EAx ].Vector_3D_Type.Z
          Mov EAx, Init
          MovUPD Xmm1, [ EAx ]
          MovUPD Xmm3, [ EAx ].Vector_3D_Type.Z
          Mov EAx, My_Result
          SubPD Xmm0, Xmm1
          SubPD Xmm2, Xmm3
          MovUPD [ EAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm2
         {$Else}
          Db $66, $0F, $10, $00      { MovUPD Xmm0,[EAx] }
          Db $66, $0F, $10, $50, 16  { MovUPD Xmm2,[EAx+16] }
          Mov EAx, Init
          Db $66, $0F, $10, $08      { MovUPD Xmm1,[EAx] }
          Db $66, $0F, $10, $58, 16  { MovUPD Xmm3,[EAx+16] }
          Mov EAx, My_Result
          Db $66, $0F, $5C, $C1      { SubPD Xmm0,Xmm1 }
          Db $66, $0F, $5C, $D3      { SubPD Xmm2,Xmm3 }
          Db $66, $0F, $11, $00      { MovUPD [EAx],Xmm0 }
          Db $66, $0F, $11, $50, 16  { MovUPD [EAx+16],Xmm2 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of Make Vector *)  {AVX=1}
    Procedure Make_Vector_AVX_Double( Var Init, Term, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Make_Vector_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Term
          Mov R8, Init
          VMovUPD Ymm0, [ RAx ]
          VMovUPD Ymm1, [ R8 ]
          Mov RAx, My_Result
          VSubPD Ymm0, Ymm0, Ymm1
          VMovUPD [ RAx ], Ymm0
        End [ 'RAx', 'R8', 'Ymm0', 'Ymm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Term
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, Init
          VMovUPD Ymm1, [ EAx ]
          Mov EAx, My_Result
          VSubPD Ymm0, Ymm0, Ymm1
          VMovUPD [ EAx ], Ymm0
         {$Else}
          Db $C5, $FD, $10, $00  { VMovUPD Ymm0,[EAx] }
          Mov EAx, Init
          Db $C5, $FD, $10, $08  { VMovUPD Ymm1,[EAx] }
          Mov EAx, My_Result
          Db $C5, $FD, $5C, $C1  { VSubPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $11, $00  { VMovUPD [EAx],Ymm0 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Make Vector *)
    Procedure Make_Vector_VFP_Single( Var Init, Term, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Make_Vector_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Term
          LdR R1, Init
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FLdD D6, [ R1, Vector_3D_Type.X ]
          FLdD D7, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FSubS S8, S8, S12 (* subtract cooresponding vector elements *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Make Vector *)
    Procedure Make_Vector_VFP_Double( Var Init, Term, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Make_Vector_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Term
          LdR R1, Init
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FLdD D8, [ R1, Vector_3D_Type.X ]
          FLdD D9, [ R1, Vector_3D_Type.Y ]
          FLdD D10, [ R1, Vector_3D_Type.Z ]
          FLdD D11, [ R1, Vector_3D_Type.W ]
          LdR R0, My_Result
          FSubD D4, D4, D8 (* subtract cooresponding vector elements *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Y ]
          FStD D6, [ R0, Vector_3D_Type.Z ]
          FStD D7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10', 'D11' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Make Vector *)
    Procedure Make_Vector_Neon_Single( Var Init, Term, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Make_Vector_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Term
          LdR R1, Init
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VLd1.32 Q1, [ R1 ]
          LdR R0, My_Result
          VSub.F32 Q0, Q0, Q1
          VSt1.32 Q0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F (* VLd1.32 Q0,[R0] *)
          .Long 0xF4212A8F (* VLd1.32 Q1,[R1] *)
          LdR R0, My_Result
          .Long 0xF2200D42 (* VSub.F32 Q0,Q0,Q1 *)
          .Long 0xF4000A8F (* VSt1.32 Q0,[R0] *)
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Term
          LdR X1, Init
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          LdR X0, My_Result
          FSub V0.4S, V0.4S, V1.4S
          St1 { V0.4S }, [ X0 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          LdR X0, My_Result
          .Long 0x4EA1D400  (* FSub V0.4S,V0.4S,V1.4S *)
          .Long 0x4C007800  (* St1 {V0.4S},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Make Vector *)
    Procedure Make_Vector_Neon_Double( Var Init, Term, My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Make_Vector_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Term
          LdR X1, Init
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D }, [ X1 ]
          LdR X0, My_Result
          FSub V0.2D, V0.2D, V2.2D
          FSub V1.2D, V1.2D, V3.2D
          St1 { V0.2D, V1.2D }, [ X0 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.2D,V3.2D},[X1] *)
          LdR X0, My_Result
          .Long 0x4EE2D400  (* FSub V0.2D,V0.2D,V2.2D *)
          .Long 0x4EE3D421  (* FSub V1.2D,V1.2D,V3.2D *)
          .Long 0x4C00AC00  (* St1 {V0.2D,V1.2D},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Vector magnitude.

    As previously defined.

***************************************)

   (* The normal version of Vector Magnitude *)
    Procedure Vector_Magnitude_Normal( Var V: Vector_3D_Type; Var My_Result: Extended );
      Const
        Title = 'Vector_Magnitude_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := Sqrt( ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, V
        Mov EDi, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd St
        FMulP
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd St
        FMulP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd St
        FMulP
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push ESi
        Mov ESi, V
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMul St(0), St(0)
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMul St(0), St(0)
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMul St(0), St(0)
        Mov ESi, My_Result
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ ESi ]
        Pop ESi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, V
        LEs Di, My_Result
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul St( 0 ), St( 0 )
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul St( 0 ), St( 0 )
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul St( 0 ), St( 0 )
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ Es:Di ]
        Pop Ds
        FWait
      End;
     {$Else}
      Const
        Title = 'Vector_Magnitude_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, V
          FLd dword ptr [ RAx ].Vector_3D_Type.X
          FMul St(0), St(0)
          Fld dword ptr [ RAx ].Vector_3D_Type.Y
          FMul St(0), St(0)
          Fld dword ptr [ RAx ].Vector_3D_Type.Z
          FMul St(0), St(0)
          Mov RAx, My_Result
          FAddP
          FAddP
          FSqRt
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, V
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R0, Vector_3D_Type.Y ]
          LdFS F2, [ R0, Vector_3D_Type.Z ]
          MuFD F0, F0, F0
          MuFD F1, F1, F1
          MuFD F2, F2, F2
          LdR R0, My_Result
          AdFD F0, F0, F1
          AdFD F0, F0, F2
          SqtD F1, F0
          StFD F1, [ R0 ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, V
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FCvtDS D2, S2  (* These must be done in this order to prevent corruption *)
          FCvtDS D1, S1  (* " *)
          FCvtDS D0, S0  (* " *)
          FMulD D2, D2, D2
          FMAcD D2, D1, D1
          FMAcD D2, D0, D0
          FSqRtD D0, D2
          FStD D0, [ R0 ]
        End [ 'R0', 'D0', 'D1', 'D2' ];
       {$Else}
        My_Result := Sqrt( ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z ) );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdR S2, [ X0, Vector_3D_Type.Z ]
          FCvt D4, S2
          FCvt D3, S1
          FCvt D2, S0
          FMul D0, D4, D4
          FMAdd D0, D3, D3, D0
          FMAdd D0, D2, D2, D0
          FSqRt D1, D0
          StR D1, [ X1 ]
        End [ 'X0', 'X1', 'D0', 'D1', 'D2', 'D3', 'D4' ];
       {$Else}
        My_Result := Sqrt( ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z ) );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf}
     {$EndIf}

   (* The double precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, V
        Mov EDi, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd St
        FMulP
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd St
        FMulP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd St
        FMulP
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Mov EAx, V
        FLd qword ptr [ EAx ].Vector_3D_Type.X
        FMul St(0), St(0)
        FLd qword ptr [ EAx ].Vector_3D_Type.Y
        FMul St(0), St(0)
        FLd qword ptr [ EAx ].Vector_3D_Type.Z
        FMul St(0), St(0)
        Mov EAx, My_Result
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ EAx ]
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, V
        LEs Di, My_Result
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul St( 0 ), St( 0 )
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul St( 0 ), St( 0 )
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul St( 0 ), St( 0 )
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ Es:Di ]
        Pop Ds
        FWait
      End;
     {$Else}
      Const
        Title = 'Vector_Magnitude_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, V
          FLd qword ptr [ RAx ].Vector_3D_Type.X
          FMul St(0), St(0)
          FLd qword ptr [ RAx ].Vector_3D_Type.Y
          FMul St(0), St(0)
          FLd qword ptr [ RAx ].Vector_3D_Type.Z
          FMul St(0), St(0)
          Mov RAx, My_Result
          FAddP
          FAddP
          FSqRt
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, V
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R0, Vector_3D_Type.Y ]
          MuFD F0, F0, F0
          LdFD F2, [ R0, Vector_3D_Type.Z ]
          MuFD F1, F1, F1
          MuFD F2, F2, F2
          AdFD F0, F0, F1
          LdR R0, My_Result
          AdFD F0, F0, F2
          SqtD F1, F0
          StFD F1, [ R0 ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, V
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulD D0, D0, D0
          FMAcD D0, D1, D1
          FMAcD D0, D2, D2
          FSqRtD D0, D0
          FStD D0, [ R0 ]
        End [ 'R0', 'D0', 'D1', 'D2' ];
       {$Else}
        My_Result := Sqrt( ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z ) );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdR D2, [ X0, Vector_3D_Type.Z ]
          FMul D0, D0, D0
          FMAdd D0, D1, D1, D0
          FMAdd D0, D2, D2, D0
          FSqRt D1, D0
          StR D1, [ X1 ]
        End [ 'X0', 'X1', 'D0', 'D1', 'D2' ];
       {$Else}
        My_Result := Sqrt( ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z ) );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_Extended( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, V
        Mov EDi, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd St
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd St
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd St
        FMulP
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Mov EAx, V
        FLd tbyte ptr [ EAx ].Vector_3D_Type.X
        FMul St(0), St(0)
        FLd tbyte ptr [ EAx ].Vector_3D_Type.Y
        FMul St(0), St(0)
        FLd tbyte ptr [ EAx ].Vector_3D_Type.Z
        FMul St(0), St(0)
        Mov EAx, My_Result
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ EAx ]
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, V
        LEs Di, My_Result
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FMul St( 0 ), St( 0 )
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul St( 0 ), St( 0 )
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul St( 0 ), St( 0 )
        FAddP
        FAddP
        FSqRt
        FStP tbyte ptr [ Es:Di ]
        Pop Ds
        FWait
      End;
     {$Else}
      Const
        Title = 'Vector_Magnitude_Extended';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, V
          FLd tbyte ptr [ RAx ].Vector_3D_Type.X
          FMul St(0), St(0)
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Y
          FMul St(0), St(0)
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Z
          FMul St(0), St(0)
          Mov RAx, My_Result
          FAddP
          FAddP
          FSqRt
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
        My_Result := Sqrt( ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z ) );
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_3DNow_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef AMD64}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude_3DNow_Single starting' );
       {$EndIf}
        Asm
          Mov RAx, V
          MovQ MM0, [ RAx ]
          MovD MM1, dword ptr [ RAx ].Vector_3D_Type.Z
          PFMul MM0, MM0
          Mov RAx, My_Result
          PFMul MM1, MM1
          PFAcc MM0, MM1
          PFAcc MM0, MM0
          MovD [ RAx ], MM0
          FEMMS
          FLd dword ptr [ RAx ]
          FSqRt
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'MM0', 'MM1' ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude_3DNow_Single finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, V
        Db $0F, $6F, $06       { MovQ MM0,[ESi].Vector_3D_Type.X }
        Db $0F, $6E, $4E, 8    { MovD MM1,[ESi].Vector_3D_Type.Z }
        Db $0F, $0F, $C0, $B4  { PFMul MM0,MM0 }
        Mov EDi, My_Result
        Db $0F, $0F, $C9, $B4  { PFMul MM1,MM1 }
        Db $0F, $0F, $C1 ,$AE  { PFAcc MM0,MM1 }
        Db $0F, $0F, $C0, $AE  { PFAcc MM0,MM0 }
        Db $0F, $7E, $07       { MovD [EDi],MM0 }
        Dw $0E0F
        FLd dword ptr [ EDi ]
        FSqRt
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push ESi
          Push EDi
          Mov ESi, V
          Db $0F, $6F, $06       { MovQ MM0,[ESi].Vector_3D_Type.X }
          Db $0F, $6E, $4E, 8    { MovD MM1,[ESi].Vector_3D_Type.Z }
          Db $0F, $0F, $C0, $B4  { PFMul MM0,MM0 }
          Mov EDi, My_Result
          Db $0F, $0F, $C9, $B4  { PFMul MM1,MM1 }
          Db $0F, $0F, $C1 ,$AE  { PFAcc MM0,MM1 }
          Db $0F, $0F, $C0, $AE  { PFAcc MM0,MM0 }
          Db $0F, $7E, $07       { MovD [EDi],MM0 }
          Dw FEMMS
          FLd dword ptr [ EDi ]
          FSqRt
          FStP tbyte ptr [ EDi ]
          Pop EDi
          Pop ESi
          FWait
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude_3DNow_Single starting' );
       {$EndIf}
       { This should never get called }
        RunError( Invalid_Function );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

   (* The SSE single precision version of Vector Magnitude *)  {SSE=4.1}
    Procedure Vector_Magnitude_SSE_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude_SSE_Single';
        Mask = $71; { Note that the high nibble of this mask eliminates W }
     {$IfDef AMD64}
      Var
        Temp_Result: Single;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Original code worked with Windows64, but this section had to be rewritten to work with Linux64 }
        Asm
          Mov R8, V
          MovUPS Xmm0, [ R8 ]
          DPPS Xmm0, Xmm0, Mask
          MovSS Temp_Result, Xmm0
        End [ 'R8', 'Xmm0' ];
        My_Result := Sqrt( Temp_Result );
       {$Else}
       {$IfDef Intel32}
        Asm
          Push ESi
          Push EDi
          Mov ESi, V
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ ESi ]
          DPPS Xmm0, Xmm0, Mask
          Mov EDi, My_Result
          MovSS [ EDi ], Xmm0
         {$Else}
          Db $0F, $10, $06
          Db $66, $0F, $3A, $40, $C0, $71
          Mov EDi, My_Result
          Db $F3, $0F, $11, $07
         {$EndIf} {SSE}
         { Convert single to extended }
          FLd dword ptr [ EDi ]
          FSqrt
          FStP tbyte ptr [ EDi ]
          Pop EDi
          Pop ESi
          FWait
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Vector Magnitude *)  {SSE=4.1}
    Procedure Vector_Magnitude_SSE_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude_SSE_Double';
        Mask1 = $31;  { High nibble includes X & Y }
        Mask2 = $11;  { High nibble includes Z, but not W }
     {$IfDef AMD64}
      Var
        Temp_Result: Double;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, V
          MovUPD Xmm0, [ RSi ].Vector_3D_Type.X
          MovUPD Xmm1, [ RSi ].Vector_3D_Type.Z
          DPPD Xmm0, Xmm0, Mask1
          DPPD Xmm1, Xmm1, Mask2
          AddSD Xmm0, Xmm1
          SqrtSD Xmm0, Xmm0
          MovSD Temp_Result, Xmm0
        End [ 'RSi', 'Xmm0', 'Xmm1' ];
        My_Result := Temp_Result;
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Push EAx
          Mov EAx, V
          Db $66, $0F, $10, $00
          Db $66, $0F, $10, $48, 16
          Db $66, $0F, $3A, $41, $C0, $31
          Db $66, $0F, $3A, $41, $C9, $11
          Mov EAx, My_Result
          Db $F2, $0F, $58, $C1
          Db $F2, $0F, $11, $00
          FLd qword ptr [ EAx ]
          FSqRt
          FStP tbyte ptr [ EAx ]
          Pop EAx
          FWait
        End;
       {$Else}
        Asm
          Push EAx
          Mov EAx, V
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.Z
          DPPD Xmm0, Xmm0, Mask1
          DPPD Xmm1, Xmm1, Mask2
          Mov EAx, My_Result
          AddSD Xmm0, Xmm1
          MovSD [ EAx ], Xmm0
         {$Else}
          Db $66, $0F, $10, $00              { MovUPD Xmm0,[EAx].Vector_3D_Type.X }
          Db $66, $0F, $10, $48, 16          { MovUPD Xmm1,[EAx].Vector_3D_Type.Z }
          Db $66, $0F, $3A, $41, $C0, Mask1  { DPPD Xmm0,Xmm0,Mask1 }
          Db $66, $0F, $3A, $41, $C9, Mask2  { DPPD Xmm1,Xmm1,Mask2 }
          Mov EAx, My_Result
          Db $F2, $0F, $58, $C1              { AddSD Xmm0,Xmm1 }
          Db $F2, $0F, $11, $00              { MovSD [EAx],Xmm0 }
         {$EndIf} {SSE}
         { Converts double to extended with full precision }
          FLd qword ptr [ EAx ]
          FSqRt
          FStP tbyte ptr [ EAx ]
          Pop EAx
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of Vector Magnitude *)  {AVX=1}
    Procedure Vector_Magnitude_AVX_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude_AVX_Double';
      Var
        Hold: Double;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, V
          VMovUPD Ymm0, [ R8 ]
          VMulPD Ymm1, Ymm0, Ymm0
          VExtractF128 Xmm0, Ymm1, 1
          HAddPD Xmm1, Xmm1
          AddSD Xmm0, Xmm1
          SqrtSD Xmm0, Xmm0
          MovSD Hold, Xmm0
        End [ 'R8', 'Ymm0', 'Ymm1' ];
        My_Result := Hold;
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, V
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, My_Result
          VMulPD Ymm1, Ymm0, Ymm0
          VExtractF128 Xmm0, Ymm1, 1
          HAddPD Xmm1, Xmm1
          AddSD Xmm0, Xmm1
          MovSD [ EAx ], Xmm0
         {$Else}
          Db $C5, $FD, $10, $00          { VMovUPD Ymm0,[EAx] }
          Mov EAx, My_Result
          Db $C5, $FD, $59, $C8          { VMulPD Ymm1,Ymm0,Ymm0 }
          Db $C4, $E3, $7D, $19, $C8, 1  { VExtractF128 Xmm0,Ymm1,1 }
          Db $66, $0F, $7C, $C9          { HAddPD Xmm1,Xmm1 }
          Db $F2, $0F, $58, $C1          { AddSD Xmm0,Xmm1 }
          Db $F2, $0F, $11, $00          { MovSD [EAx],Xmm0 }
         {$EndIf} {AVX}
          FLd qword ptr [ EAx ]
          FSqRt
          FStP tbyte ptr [ EAx ]
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_VFP_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, V
          LdR R1, My_Result
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdS S2, [ R0, Vector_3D_Type.Z ]
          FCvtDS D4, S0
          FCvtDS D5, S1
          FCvtDS D6, S2
          FMulD D4, D4, D4 (* Multiply the vector elements by themselves *)
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FSqRtD D0, D0
          FStD D0, [ R1 ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D4', 'D5', 'D6'  ];
       {$Else}
        My_Result := 0.0;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_VFP_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, V
          LdR R1, My_Result
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FMulD D4, D4, D4 (* Multiply the vector elements by themselves *)
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FSqRtD D0, D0
          FStD D0, [ R1 ]
        End [ 'R0', 'R1', 'D0', 'D4', 'D5', 'D6', 'D7'  ];
       {$Else}
        My_Result := 0.0;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_Neon_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, V
         {$IfDef Neon}
          VLd1.32  Q0, [ R0 ]
          LdR R0, My_Result
          VMul.F32 Q0, Q0, Q0
          VAdd.F32 S0, S0, S1
          VAdd.F32 S0, S0, S2
          VCvt.F64.F32 D0, S0
          VSqrt.F64 D0, D0
          VSt1.64, D0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32  Q0,[R0] *)
          LdR R0, My_Result
          .Long 0xF3000D50  (* VMul.F32 Q0,Q0,Q0 *)
          .Long 0xEE300A20  (* VAdd.F32 S0,S0,S1 *)
          .Long 0xEE300A01  (* VAdd.F32 S0,S0,S2 *)
          .Long 0xEEB70AC0  (* VCvt.F64.F32 D0,S0 *)
          .Long 0xEEB10BC0  (* VSqrt.F64 D0,D0 *)
          .Long 0xF40007CF  (* VSt1.64, D0,[R0] *)
         {$EndIf}
        End [ 'R0', 'D0', 'D1' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ins V0.S[3], WZR
          FMul V0.4S, V0.4S, V0.4S
          FAddP V0.4S, V0.4S, V0.4S
          FAddP S0, V0.2S
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4E1C1FE0  (* Ins V0.S[3],WZR *)
          .Long 0x6E20DC00  (* FMul V0.4S,V0.4S,V0.4S *)
          .Long 0x6E20D400  (* FAddP V0.4S,V0.4S,V0.4S *)
          .Long 0x7E30D800  (* FAddP S0,V0.2S *)
         {$EndIf}
          FSqRt S0, S0
          FCvt D0, S0
          StR D0, [ X1 ]
        End [ 'X0', 'X1', 'Q0', 'S0', 'D0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Vector Magnitude *)
    Procedure Vector_Magnitude_Neon_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ins V1.D[1], XZR
          FMul V0.2D, V0.2D, V0.2D
          FMul V1.2D, V1.2D, V1.2D
          FAddP V0.2D, V0.2D, V1.2D
          FAddP D0, V0.2D
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4E181FE1  (* Ins V1.D[1],XZR *)
          .Long 0x6E60DC00  (* FMul V0.2D,V0.2D,V0.2D *)
          .Long 0x6E61DC21  (* FMul V1.2D,V1.2D,V1.2D *)
          .Long 0x6E61D400  (* FAddP V0.2D,V0.2D,V1.2D *)
          .Long 0x7E70D800  (* FAddP D0,V0.2D *)
         {$EndIf}
          FSqRt D0, D0
          StR D0, [ X1 ]
        End [ 'X0', 'X1', 'Q0', 'Q1', 'D0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Vector magnitude 2.

    As previously defined.

***************************************)

   (* The normal version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_Normal( Var V: Vector_3D_Type; Var My_Result: Extended );
      Const
        Title = 'Vector_Magnitude2_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, V
        Mov EDi, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd St
        FMulP
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd St
        FMulP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd St
        FMulP
        FAddP
        FAddP
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push ESi
        Mov ESi, V
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMul St(0), St(0)
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMul St(0), St(0)
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMul St(0), St(0)
        Mov ESi, My_Result
        FAddP
        FAddP
        FStP [ ESi ].Extended
        Pop ESi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, V
        LEs Di, My_Result
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul St( 0 ), St( 0 )
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul St( 0 ), St( 0 )
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul St( 0 ), St( 0 )
        FAddP
        FAddP
        FStP tbyte ptr [ Es:Di ]
        Pop Ds
        FWait
      End;
     {$Else}
      Const
        Title = 'Vector_Magnitude2_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, V
          FLd dword ptr [ RAx ].Vector_3D_Type.X
          FMul St(0), St(0)
          Fld dword ptr [ RAx ].Vector_3D_Type.Y
          FMul St(0), St(0)
          Fld dword ptr [ RAx ].Vector_3D_Type.Z
          FMul St(0), St(0)
          Mov RAx, My_Result
          FAddP
          FAddP
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, V
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R0, Vector_3D_Type.Y ]
          MuFD F0, F0, F0
          LdFS F2, [ R0, Vector_3D_Type.Z ]
          MuFD F1, F1, F1
          MuFD F2, F2, F2
          LdR R0, My_Result
          AdFD F0, F0, F1
          AdFD F0, F0, F2
          StFD F0, [ R0 ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, V
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FCvtDS D2, S2  (* These must be done in this order to prevent corruption *)
          FCvtDS D1, S1  (* " *)
          FCvtDS D0, S0  (* " *)
          FMulD D2, D2, D2
          FMAcD D2, D1, D1
          FMAcD D2, D0, D0
          FStD D2, [ R0 ]
        End [ 'R0', 'D0', 'D1', 'D2' ];
       {$Else}
        My_Result := ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdR S2, [ X0, Vector_3D_Type.Z ]
          FCvt D4, S2
          FCvt D3, S1
          FCvt D2, S0
          FMul D0, D4, D4
          FMAdd D0, D3, D3, D0
          FMAdd D0, D2, D2, D0
          StR D0, [ X1 ]
        End [ 'X0', 'X1', 'D0', 'D1', 'D2', 'D3', 'D4' ];
       {$Else}
        My_Result := ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf}
     {$EndIf}

   (* The double precision version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, V
        Mov EDi, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd St
        FMulP
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd St
        FMulP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd St
        FMulP
        FAddP
        FAddP
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Mov EAx, V
        FLd qword ptr [ EAx ].Vector_3D_Type.X
        FMul St(0), St(0)
        FLd qword ptr [ EAx ].Vector_3D_Type.Y
        FMul St(0), St(0)
        FLd qword ptr [ EAx ].Vector_3D_Type.Z
        FMul St(0), St(0)
        Mov EAx, My_Result
        FAddP
        FAddP
        FStP [ EAx ].Extended
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, V
        LEs Di, My_Result
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul St( 0 ), St( 0 )
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul St( 0 ), St( 0 )
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul St( 0 ), St( 0 )
        FAddP
        FAddP
        FStP tbyte ptr [ Es:Di ]
        Pop Ds
        FWait
      End;
     {$Else}
      Const
        Title = 'Vector_Magnitude2_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, V
          FLd qword ptr [ RAx ].Vector_3D_Type.X
          FMul St(0), St(0)
          FLd qword ptr [ RAx ].Vector_3D_Type.Y
          FMul St(0), St(0)
          FLd qword ptr [ RAx ].Vector_3D_Type.Z
          FMul St(0), St(0)
          Mov RAx, My_Result
          FAddP
          FAddP
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, V
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R0, Vector_3D_Type.Y ]
          MuFD F0, F0, F0
          LdFD F2, [ R0, Vector_3D_Type.Z ]
          MuFD F1, F1, F1
          MuFD F2, F2, F2
          AdFD F0, F0, F1
          LdR R0, My_Result
          AdFD F0, F0, F2
          StFD F0, [ R0 ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, V
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulD D0, D0, D0
          FMAcD D0, D1, D1
          FMAcD D0, D2, D2
          FStD D0, [ R0 ]
        End [ 'R0', 'D0', 'D1', 'D2' ];
       {$Else}
        My_Result := ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdR D2, [ X0, Vector_3D_Type.Z ]
          FMul D0, D0, D0
          FMAdd D0, D1, D1, D0
          FMAdd D0, D2, D2, D0
          StR D0, [ X1 ]
        End [ 'X0', 'X1', 'D0', 'D1', 'D2' ];
       {$Else}
        My_Result := ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_Extended( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, V
        Mov EDi, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd St
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd St
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd St
        FMulP
        FAddP
        FAddP
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Mov EAx, V
        FLd tbyte ptr [ EAx ].Vector_3D_Type.X
        FMul St(0), St(0)
        FLd tbyte ptr [ EAx ].Vector_3D_Type.Y
        FMul St(0), St(0)
        FLd tbyte ptr [ EAx ].Vector_3D_Type.Z
        FMul St(0), St(0)
        Mov EAx, My_Result
        FAddP
        FAddP
        FStP [ EAx ].Extended
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, V
        LEs Di, My_Result
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FMul St( 0 ), St( 0 )
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul St( 0 ), St( 0 )
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul St( 0 ), St( 0 )
        FAddP
        FAddP
        FStP tbyte ptr [ Es:Di ]
        Pop Ds
        FWait
      End;
     {$Else}
      Const
        Title = 'Vector_Magnitude2_Extended';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, V
          FLd tbyte ptr [ RAx ].Vector_3D_Type.X
          FMul St(0), St(0)
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Y
          FMul St(0), St(0)
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Z
          FMul St(0), St(0)
          Mov RAx, My_Result
          FAddP
          FAddP
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
        My_Result := ( V.X * V.X ) + ( V.Y * V.Y ) + ( V.Z * V.Z );
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_3DNow_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef AMD64}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude2_3DNow_Single starting' );
       {$EndIf}
        Asm
          Mov RAx, V
          MovQ MM0, [ RAx ]
          MovD MM1, dword ptr [ RAx ].Vector_3D_Type.Z
          PFMul MM0, MM0
          Mov RAx, My_Result
          PFMul MM1, MM1
          PFAcc MM0, MM1
          PFAcc MM0, MM0
          MovD [ RAx ], MM0
          FEMMS
          FLd dword ptr [ RAx ]
          FSqRt
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'MM0', 'MM1' ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude2_3DNow_Single finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, V
        Db $0F, $6F, $06       { MovQ MM0,[ESi].Vector_3D_Type.X }
        Db $0F, $6E, $4E, 8    { MovD MM1,[ESi].Vector_3D_Type.Z }
        Db $0F, $0F, $C0, $B4  { PFMul MM0,MM0 }
        Mov EDi, My_Result
        Db $0F, $0F, $C9, $B4  { PFMul MM1,MM1 }
        Db $0F, $0F, $C1 ,$AE  { PFAcc MM0,MM1 }
        Db $0F, $0F, $C0, $AE  { PFAcc MM0,MM0 }
        Db $0F, $7E, $07       { MovD [EDi],MM0 }
        Dw $0E0F
        FLd dword ptr [ EDi ]
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude2_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push ESi
          Push EDi
          Mov ESi, V
          Db $0F, $6F, $06       { MovQ MM0,[ESi].Vector_3D_Type.X }
          Db $0F, $6E, $4E, 8    { MovD MM1,[ESi].Vector_3D_Type.Z }
          Db $0F, $0F, $C0, $B4  { PFMul MM0,MM0 }
          Mov EDi, My_Result
          Db $0F, $0F, $C9, $B4  { PFMul MM1,MM1 }
          Db $0F, $0F, $C1 ,$AE  { PFAcc MM0,MM1 }
          Db $0F, $0F, $C0, $AE  { PFAcc MM0,MM0 }
          Db $0F, $7E, $07       { MovD [EDi],MM0 }
          Dw FEMMS
          FLd dword ptr [ EDi ]
          FStP [ EDi ].Extended
          Pop EDi
          Pop ESi
          FWait
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude2_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude2_3DNow_Single starting' );
       {$EndIf}
       { This should never get called }
        RunError( Invalid_Function );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Magnitude2_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

   (* The SSE single precision version of Vector Magnitude2 *)  {SSE=4.1}
    Procedure Vector_Magnitude2_SSE_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude2_SSE_Single';
        Mask = $71; { Note that the high nibble of this mask eliminates W }
     {$IfDef AMD64}
      Var
        Temp_Result: Single;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
       { Original code worked with Windows64, but this section had to be rewritten to work with Linux64 }
        Asm
          Mov R8, V
          MovUPS Xmm0, [ R8 ].Vector_3D_Type
          DPPS Xmm0, Xmm0, Mask
          MovSS Temp_Result, Xmm0
        End [ 'R8', 'Xmm0' ];
        My_Result := Temp_Result;
       {$Else}
       {$IfDef Intel32}
        Asm
          Push ESi
          Push EDi
          Mov ESi, V
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ ESi ]
          DPPS Xmm0, Xmm0, Mask
          Mov EDi, My_Result
          MovSS [ EDi ], Xmm1
         {$Else}
          Db $0F, $10, $06                 { MovUPS Xmm0,[ESi] }
          Db $66, $0F, $3A, $40, $C0, $71  { DPPS Xmm0,Xmm0,Mask }
          Mov EDi, My_Result
          Db $F3, $0F, $11, $07            { MovSS [EDi],Xmm0 }
         {$EndIf} {SSE}
         { Convert single to extended }
          FLd dword ptr [ EDi ]
          FStP tbyte ptr [ EDi ]
          Pop EDi
          Pop ESi
          FWait
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Vector Magnitude2 *)  {SSE=4.1}
    Procedure Vector_Magnitude2_SSE_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude2_SSE_Double';
        Mask1 = $31;  { High nibble includes X & Y }
        Mask2 = $11;  { High nibble includes Z, but not W }
     {$IfDef AMD64}
      Var
        Temp_Result: Double;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, V
          MovUPD Xmm0, [ RSi ].Vector_3D_Type.X
          MovUPD Xmm1, [ RSi ].Vector_3D_Type.Z
          DPPD Xmm0, Xmm0, Mask1
          DPPD Xmm1, Xmm1, Mask2
          AddSD Xmm0, Xmm1
          MovSD Temp_Result, Xmm0
        End [ 'RSi', 'Xmm0', 'Xmm1' ];
        My_Result := Temp_Result;
       {$Else}
       {$IfDef Intel32}
        Asm
          Push ESi
          Push EDi
          Mov ESi, V
          Mov EDi, My_Result
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ ESi ].Vector_3D_Type.X
          MovUPD Xmm1, [ ESi ].Vector_3D_Type.Z
          DPPD Xmm0, Xmm0, Mask1
          DPPD Xmm1, Xmm1, Mask2
          AddSD Xmm0, Xmm1
          MovSD [ EDi ], Xmm0
         {$Else}
          Db $66, $0F, $10, $06            { MovUPD Xmm0,[ESi].Vector_3D_Type.X }
          Db $66, $0F, $10, $4E, 16        { MovUPD Xmm1,[ESi].Vector_3D_Type.Z }
          Db $66, $0F, $3A, $41, $C0, $31  { DPPD Xmm0,Xmm0,Mask1 }
          Db $66, $0F, $3A, $41, $C9, $11  { DPPD Xmm1,Xmm1,Mask2 }
          Db $F2, $0F, $58, $C1            { AddSD Xmm0,Xmm1 }
          Db $F2, $0F, $11, $07            { MovSD [EDi],Xmm0 }
         {$EndIf} {SSE}
         { Converts double to extended with full precision }
          FLd qword ptr [ EDi ]
          FStP tbyte ptr [ EDi ]
          Pop EDi
          Pop ESi
          FWait
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of Vector Magnitude2 *)  {AVX=1}
    Procedure Vector_Magnitude2_AVX_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude2_AVX_Double';
      Var
        Hold: Double;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, V
          VMovUPD Ymm0, [ R8 ]
          VMulPD Ymm1, Ymm0, Ymm0
          VExtractF128 Xmm0, Ymm1, 1
          HAddPD Xmm1, Xmm1
          AddSD Xmm0, Xmm1
          MovSD Hold, Xmm0
        End [ 'R8', 'Ymm0', 'Ymm1' ];
        My_Result := Hold;
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, V
         {$IfDef KnowSSE}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, My_Result
          VMulPD Ymm1, Ymm0, Ymm0
          VExtractF128 Xmm0, Ymm1, 1
          HAddPD Xmm1, Xmm1
          AddSD Xmm0, Xmm1
          MovSD [ EAx ], Xmm0
         {$Else}
          Db $C5, $FD, $10, $00          { VMovUPD Ymm0,[EAx] }
          Mov EAx, My_Result
          Db $C5, $FD, $59, $C8          { VMulPD Ymm1,Ymm0,Ymm0 }
          Db $C4, $E3, $7D, $19, $C8, 1  { VExtractF128 Xmm0,Ymm1,1 }
          Db $66, $0F, $7C, $C9          { HAddPD Xmm1,Xmm1 }
          Db $F2, $0F, $58, $C1          { AddSD Xmm0,Xmm1 }
          Db $F2, $0F, $11, $00          { MovSD [EAx],Xmm0 }
         {$EndIf} {SSE}
          FLd qword ptr [ EAx ]
          FStP tbyte ptr [ EAx ]
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_VFP_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude2_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, V
          LdR R1, My_Result
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdS S2, [ R0, Vector_3D_Type.Z ]
          FCvtDS D4, S0
          FCvtDS D5, S1
          FCvtDS D6, S2
          FMulD D4, D4, D4 (* This multiplies the vector elements by themselves *)
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R1 ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D4', 'D5', 'D6'  ];
       {$Else}
        My_Result := 0.0;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_VFP_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude2_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, V
          LdR R1, My_Result
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FMulD D4, D4, D4 (* This multiplies the vector elements by themselves *)
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R1 ]
        End [ 'R0', 'R1', 'D0', 'D4', 'D5', 'D6', 'D7'  ];
       {$Else}
        My_Result := 0.0;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Vector Magnitude2 *)
    Procedure Vector_Magnitude2_Neon_Single( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude2_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, V
         {$IfDef Neon}
          VLd1.32  Q0, [ R0 ]
          LdR R0, My_Result
          VMul.F32 Q0, Q0, Q0
          VAdd.F32 S0, S0, S1
          VAdd.F32 S0, S0, S2
          VCvt.F64.F32 D0, S0
          VSt1.64, D0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32  Q0,[R0] *)
          LdR R0, My_Result
          .Long 0xF3000D50  (* VMul.F32 Q0,Q0,Q0 *)
          .Long 0xEE300A20  (* VAdd.F32 S0,S0,S1 *)
          .Long 0xEE300A01  (* VAdd.F32 S0,S0,S2 *)
          .Long 0xEEB70AC0  (* VCvt.F64.F32 D0,S0 *)
          .Long 0xF40007CF  (* VSt1.64, D0,[R0] *)
         {$EndIf}
        End [ 'R0', 'D0', 'D1' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ins V0.S[3], WZR
          FMul V0.4S, V0.4S, V0.4S
          FAddP V0.4S, V0.4S, V0.4S
          FAddP S0, V0.2S
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4E1C1FE0  (* Ins V0.S[3],WZR *)
          .Long 0x6E20DC00  (* FMul V0.4S,V0.4S,V0.4S *)
          .Long 0x6E20D400  (* FAddP V0.4S,V0.4S,V0.4S *)
          .Long 0x7E30D800  (* FAddP S0,V0.2S *)
         {$EndIf}
          FCvt D0, S0
          StR D0, [ X1 ]
        End [ 'X0', 'X1', 'Q0', 'S0', 'D0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Vector Magnitude 2 *)
    Procedure Vector_Magnitude2_Neon_Double( Var V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Vector_Magnitude2_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, V
          LdR X1, My_Result
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ins V1.D[1], XZR
          FMul V0.2D, V0.2D, V0.2D
          FMul V1.2D, V1.2D, V1.2D
          FAddP V0.2D, V0.2D, V1.2D
          FAddP D0, V0.2D
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4E181FE1  (* Ins V1.D[1],XZR *)
          .Long 0x6E60DC00  (* FMul V0.2D,V0.2D,V0.2D *)
          .Long 0x6E61DC21  (* FMul V1.2D,V1.2D,V1.2D *)
          .Long 0x6E61D400  (* FAddP V0.2D,V0.2D,V1.2D *)
          .Long 0x7E70D800  (* FAddP D0,V0.2D *)
         {$EndIf}
          StR D0, [ X1 ]
        End [ 'X0', 'X1', 'Q0', 'Q1', 'D0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Dot product.

    As previously defined.

***************************************)

   (* The normal version of Dot_Product *)
    Procedure Dot_Product_Normal( Var U, V: Vector_3D_Type; Var My_Result: Extended );
      Const
        Title = 'Dot_Product_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := ( U.X * V.X ) + ( U.Y * V.Y ) + ( U.Z * V.Z );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Dot_Product *)
    Procedure Dot_Product_Single( Var U, V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, U
        Mov ESi, V
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        Mov EDi, My_Result
        FAddP
        FAddP
        FStP tbyte ptr [ EDi ]
        Fwait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        Mov EDi, U
        Mov ESi, V
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FMul dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FMul dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FMul dword ptr [ ESi ].Vector_3D_Type.Z
        Mov EDi, My_Result
        FAddP
        FAddP
        FStP [ EDi ].Extended
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, U
        LDs Si, V
        FLd dword ptr [ Es:Di ].Vector_3D_Type.X
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.X
        FLd dword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd dword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Z
        LEs Di, My_Result
        FAddP
        Pop Ds
        FAddP
        FStP tbyte ptr [ Es:Di ]
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, U
          Mov RSi, V
          FLd dword ptr [ RAx ].Vector_3D_Type.X
          FMul dword ptr [ RSi ].Vector_3D_Type.X
          FLd dword ptr [ RAx ].Vector_3D_Type.Y
          FMul dword ptr [ RSi ].Vector_3D_Type.Y
          FLd dword ptr [ RAx ].Vector_3D_Type.Z
          FMul dword ptr [ RSi ].Vector_3D_Type.Z
          Mov RAx, My_Result
          FAddP
          FAddP
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, U
          LdR R1, V
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.X ]
          MuFD F0, F0, F1
          LdFS F2, [ R0, Vector_3D_Type.Y ]
          LdFS F1, [ R1, Vector_3D_Type.Y ]
          MuFD F2, F2, F1
          LdFS F3, [ R0, Vector_3D_Type.Z ]
          LdFS F1, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          MuFD F3, F3, F1
          AdFD F0, F0, F2
          AdFD F0, F0, F3
          StFD F0, [ R0 ]
        End [ 'R0', 'R1', 'F0', 'F1', 'F2', 'F3' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, U
          LdR R1, V
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          FLdD D2, [ R1, Vector_3D_Type.X ]
          FLdD D3, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulS S0, S0, S4
          FMAcS S0, S1, S5
          FMAcS S0, S2, S6
          FCvtDS D0, S0
          FStD D0, [ R0 ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        My_Result := ( U.X * V.X ) + ( U.Y * V.Y ) + ( U.Z * V.Z );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, U
          LdR X1, V
          LdP S1, S2, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdR S3, [ X0, Vector_3D_Type.Z ]
          LdR S6, [ X1, Vector_3D_Type.Z ]
          LdR X0, My_Result
          FMul S0, S1, S4
          FMAdd S0, S2, S5, S0
          FMAdd S0, S3, S6, S0
          FCvt D0, S0
          StR D0, [ X0 ]
        End [ 'X0', 'X1', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6' ];
       {$Else}
        My_Result := ( U.X * V.X ) + ( U.Y * V.Y ) + ( U.Z * V.Z );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version fo Dot_Product *)
    Procedure Dot_Product_Double( Var U, V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, U
        Mov ESi, V
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        Mov EDi, My_Result
        FAddP
        FAddP
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        Mov EDi, U
        Mov ESi, V
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FMul qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FMul qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FMul qword ptr [ ESi ].Vector_3D_Type.Z
        Mov EDi, My_Result
        FAddP
        FAddP
        FStP [ EDi ].Extended
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, U
        LDs Si, V
        FLd qword ptr [ Es:Di ].Vector_3D_Type.X
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.X
        FLd qword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd qword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Z
        LEs Di, My_Result
        FAddP
        Pop Ds
        FAddP
        FStP tbyte ptr [ Es:Di ]
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_Double starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, U
          Mov RSi, V
          FLd qword ptr [ RAx ].Vector_3D_Type.X
          FMul qword ptr [ RSi ].Vector_3D_Type.X
          FLd qword ptr [ RAx ].Vector_3D_Type.Y
          FMul qword ptr [ RSi ].Vector_3D_Type.Y
          FLd qword ptr [ RAx ].Vector_3D_Type.Z
          FMul qword ptr [ RSi ].Vector_3D_Type.Z
          Mov RAx, My_Result
          FAddP
          FAddP
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, U
          LdR R1, V
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.X ]
          MuFD F0, F0, F1
          LdFD F2, [ R0, Vector_3D_Type.Y ]
          LdFD F1, [ R1, Vector_3D_Type.Y ]
          MuFD F2, F2, F1
          LdFD F3, [ R0, Vector_3D_Type.Z ]
          LdFD F1, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          MuFD F3, F3, F1
          AdFD F0, F0, F2
          AdFD F0, F0, F3
          StFD F0, [ R0 ]
        End [ 'R0', 'R1', 'F0', 'F1', 'F2', 'F3' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, U
          LdR R1, V
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R1, Vector_3D_Type.X ]
          FLdD D4, [ R1, Vector_3D_Type.Y ]
          FLdD D5, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulD D0, D0, D3
          FMAcD D0, D1, D4
          FMAcD D0, D2, D5
          FStD D0, [ R0 ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5' ];
       {$Else}
        My_Result := ( U.X * V.X ) + ( U.Y * V.Y ) + ( U.Z * V.Z );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, U
          LdR X1, V
          LdR X2, My_Result
          LdP D1, D2, [ X0, Vector_3D_Type.X ]
          LdP D4, D5, [ X1, Vector_3D_Type.X ]
          LdR D3, [ X0, Vector_3D_Type.Z ]
          LdR D6, [ X1, Vector_3D_Type.Z ]
          FMul D0, D1, D4
          FMAdd D0, D2, D5, D0
          FMAdd D0, D3, D6, D0
          StR D0, [ X2 ]
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6' ];
       {$Else}
        My_Result := ( U.X * V.X ) + ( U.Y * V.Y ) + ( U.Z * V.Z );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_Double finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version fo Dot_Product *)
    Procedure Dot_Product_Extended( Var U, V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, U
        Mov ESi, V
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        Mov EDi, My_Result
        FAddP
        FAddP
        FStP tbyte ptr [ EDi ]
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        Mov EDi, U
        Mov ESi, V
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        Mov EDi, My_Result
        FAddP
        FAddP
        FStP [ EDi ].Extended
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, U
        LDs Si, V
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FMulP
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FMulP
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FMulP
        LEs Di, My_Result
        FAddP
        FAddP
        Pop Ds
        FStP tbyte ptr [ Es:Di ]
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, U
          Mov RSi, V
          FLd tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FMulP
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FMulP
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FMulP
          Mov RAx, My_Result
          FAddP
          FAddP
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
        My_Result := ( U.X * V.X ) + ( U.Y * V.Y ) + ( U.Z * V.Z );
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version fo Dot_Product *)
    Procedure Dot_Product_3DNow_Single( Var U, V: Vector_3D_Type; Var My_Result: Extended ); Far;
     {$IfDef AMD64}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_3DNow_Single starting' );
       {$EndIf}
        Asm
          Mov RAx, U
          MovQ MM0, [ RAx ]
          MovD MM1, dword ptr [ RAx ].Vector_3D_Type.Z
          Mov RAx, V
          PFMul MM0, [ RAx ]
          PFMul MM1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          PFAcc MM0, MM1
          PFAcc MM0, MM0
          MovD [ RAx ], MM0
          FEMMS
          FLd dword ptr [ RAx ]
          FStP [ RAx ].Extended
          FWait
        End [ 'RAx', 'MM0', 'MM1', 'St(0)' ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_3DNow_Single finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, U
        Mov EDi, V
        Db $0F, $6F, $06         { MovQ MM0,[ESi].Vector_3D_Type.X }
        Db $0F, $6E, $4E, 8      { MovD MM1,[ESi].Vector_3D_Type.Z }
        Db $0F, $0F, $07, $B4    { PFMul MM0,[EDi].Vector_3D_Type.X }
        Mov ESi, My_Result
        Db $0F, $0F, $4F, 8, $B4 { PFMul MM1,[EDi].Vector_3D_Type.Z }
        Db $0F, $0F, $C1 ,$AE    { PFAcc MM0,MM1 }
        Db $0F, $0F, $C0, $AE    { PFAcc MM0,MM0 }
        Db $0F, $7E, $06         { MovD [ESi],MM0 }
        Dw $0E0F
        FLd dword ptr [ ESi ]
        FStP tbyte ptr [ ESi ]
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push ESi
          Push EDi
          Mov ESi, U
          Mov EDi, V
          Db $0F, $6F, $06         { MovQ MM0,[ESi].Vector_3D_Type.X }
          Db $0F, $6E, $4E, 8      { MovD MM1,[ESi].Vector_3D_Type.Z }
          Db $0F, $0F, $07, $B4    { PFMul MM0,[EDi].Vector_3D_Type.X }
          Mov ESi, My_Result
          Db $0F, $0F, $4F, 8, $B4 { PFMul MM1,[EDi].Vector_3D_Type.Z }
          Db $0F, $0F, $C1 ,$AE    { PFAcc MM0,MM1 }
          Db $0F, $0F, $C0, $AE    { PFAcc MM0,MM0 }
          Db $0F, $7E, $06         { MovD [ESi],MM0 }
          Dw FEMMS
          FLd dword ptr [ ESi ]
          FStP [ ESi ].Extended
          Pop EDi
          Pop ESi
          FWait
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_3DNow_Single starting' );
       {$EndIf}
       { This should never get called }
        RunError( Invalid_Function );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dot_Product_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

   (* The SSE single precision version of Dot Product *)  {SSE=4.1}
    Procedure Dot_Product_SSE_Single( Var U, V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Dot_Product_SSE_Single';
        Mask = $71; { Note that the high nibble of this Mask eliminates W }
     {$IfDef AMD64}
      Var
        Temp_Result: Single;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, U
          MovUPS Xmm0, [ R8 ]
          Mov R9, V
          MovUPS Xmm1, [ R9 ]
          DPPS Xmm0, Xmm1, Mask
          MovSS Temp_Result, Xmm0
        End [ 'R8', 'R9', 'Xmm0', 'Xmm1' ];
        My_Result := Temp_Result;
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, U
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ EAx ]
          Mov EAx, V
          MovUPS Xmm1, [ EAx ]
          DPPS Xmm0, Xmm1, Mask
          Mov EAx, My_Result
          MovSS [ EAx ], Xmm0
         {$Else}
          Db $0F, $10, $00                 { MovUPS Xmm0,[EAx] }
          Mov EAx, V
          Db $0F, $10, $08                 { MovUPS Xmm1,[EAx] }
          Db $66, $0F, $3A, $40, $C1, $71  { DPPS Xmm0,Xmm1,Mask }
          Mov EAx, My_Result
          Db $F3, $0F, $11, $00            { MovSS [EAx],Xmm0 }
         {$EndIf} {SSE}
         { Convert the value from single to extended }
          FLd dword ptr [ EAx ]
          FStP tbyte ptr [ EAx ]
          Pop EAx
          FWait
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Dot Product *)  {SSE=4.1}
    Procedure Dot_Product_SSE_Double( Var U, V: Vector_3D_Type; Var My_Result: Extended ); Far;
      Const
        Title = 'Dot_Product_SSE_Double';
        Mask1 = $31;
        Mask2 = $11;
      Var
        Hold: Double;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, U
          Mov R9, V
          MovUPD Xmm0, [ R8 ].Vector_3D_Type.X
          MovUPD Xmm1, [ R8 ].Vector_3D_Type.Z
          MovUPD Xmm2, [ R9 ].Vector_3D_Type.X
          MovUPD Xmm3, [ R9 ].Vector_3D_Type.Z
          DPPD Xmm0, Xmm2, Mask1
          DPPD Xmm1, Xmm3, Mask2
          AddSD Xmm0, Xmm1
          MovSD Hold, Xmm0
        End [ 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
        My_Result := Hold;
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, U
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.Z
          Mov EAx, V
          MovUPD Xmm2, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ EAx ].Vector_3D_Type.Z
          Mov EAx, My_Result
          DPPD Xmm0, Xmm2, Mask1
          DPPD Xmm1, Xmm3, Mask2
          AddSD Xmm0, Xmm1
          MovSD [ EAx ], Xmm0
         {$Else}
          Db $66, $0F, $10, $00            { MovUPD Xmm0,[EAx].Vector_3D_Type.X }
          Db $66, $0F, $10, $48, 16        { MovUPD Xmm1,[EAx].Vector_3D_Type.Z }
          Mov EAx, V
          Db $66, $0F, $10, $10            { MovUPD Xmm2,[EAx].Vector_3D_Type.X }
          Db $66, $0F, $10, $58, 16        { MovUPD Xmm3,[EAx].Vector_3D_Type.Z }
          Mov EAx, My_Result
          Db $66, $0F, $3A, $41, $C2, $31  { DPPD Xmm0,Xmm2,Mask1 }
          Db $66, $0F, $3A, $41, $CB, $11  { DPPD Xmm1,Xmm3,Mask2 }
          Db $F2, $0F, $58, $C1            { AddSD Xmm0,Xmm1 }
          Db $F2, $0F, $11, $00            { MovSD [EAx],Xmm0 }
         {$EndIf} {SSE}
         { Convert double to extended }
          FLd qword ptr [ EAx ]
          FStP tbyte ptr [ EAx ]
          Pop EAx
          FWait
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Dot_Product *)
    Procedure Dot_Product_VFP_Single( Var U, V: Vector_3D_Type; Var My_Result: Extended );
      Const
        Title = 'Dot_Product_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, U
          LdR R1, V
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FLdD D6, [ R1, Vector_3D_Type.X ]
          FLdD D7, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulS S8, S8, S12 (* multiplies cooresponding vector elements together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FCvtDS D0, S0
          FStD D0, [ R0 ]
        End [ 'R0', 'R1', 'D0', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        My_Result := 0.0;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Dot_Product *)
    Procedure Dot_Product_VFP_Double( Var U, V: Vector_3D_Type; Var My_Result: Extended );
      Const
        Title = 'Dot_Product_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, U
          LdR R1, V
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D8, [ R1, Vector_3D_Type.X ]
          FLdD D9, [ R1, Vector_3D_Type.Y ]
          FLdD D10, [ R1, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulD D4, D4, D8 (* multiplies cooresponding vector elements together *)
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R0 ]
        End [ 'R0', 'R1', 'D0', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10', 'D11' ];
       {$Else}
        My_Result := 0.0;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Dot_Product *)
    Procedure Dot_Product_Neon_Single( Var U, V: Vector_3D_Type; Var My_Result: Extended );
      Const
        Title = 'Dot_Product_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, U
          LdR R1, V
         {$IfDef Neon}
          VLd1.32  Q0, [ R0 ]
          VLd1.32  Q1, [ R1 ]
          LdR R0, My_Result
          VMul.F32 Q0, Q0, Q1
          VAdd.F32 S0, S0, S1
          VAdd.F32 S0, S0, S2
          VCvt.F64.F32 D0, S0
          VSt1.64, D0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32 Q0,[R0] *)
          .Long 0xF4212A8F  (* VLd1.32 Q1,[R1] *)
          LdR R0, My_Result
          .Long 0xF3000D52  (* VMul.F32 Q0,Q0,Q1 *)
          .Long 0xEE300A20  (* VAdd.F32 S0,S0,S1 *)
          .Long 0xEE300A01  (* VAdd.F32 S0,S0,S2 *)
          .Long 0xEEB70AC0  (* VCvt.F64.F32 D0,S0 *)
          .Long 0xF40007CF  (* VSt1.64, D0,[R0] *)
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, U
          LdR X1, V
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          Ins V0.S[3], WZR
          FMul V0.4S, V0.4S, V1.4S
          LdR X0, My_Result
          FAddP V0.4S, V0.4S, V0.4S
          FAddP S0, V0.2S
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          .Long 0x4E1C1FE0  (* Ins V0.S[3],WZR *)
          .Long 0x6E21DC00  (* FMul V0.4S,V0.4S,V1.4S *)
          LdR X0, My_Result
          .Long 0x6E20D400  (* FAddP V0.4S,V0.4S,V0.4S *)
          .Long 0x7E30D800  (* FAddP S0,V0.2S *)
         {$EndIf}
          FCvt D0, S0
          StR D0, [ X0 ]
        End [ 'X0', 'X1', 'Q0', 'Q1', 'S0', 'D0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Dot_Product *)
    Procedure Dot_Product_Neon_Double( Var U, V: Vector_3D_Type; Var My_Result: Extended );
      Const
        Title = 'Dot_Product_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, U
          LdR X1, V
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D }, [ X1 ]
          Ins V1.D[1], XZR
          FMul V0.2D, V0.2D, V2.2D
          FMul V1.2D, V1.2D, V3.2D
          LdR X0, My_Result
          FAddP V0.2D, V0.2D, V1.2D
          FAddP D0, V0.2D
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.2D,V3.2D},[X1] *)
          .Long 0x4E181FE1  (* Ins V1.D[1],XZR *)
          .Long 0x6E62DC00  (* FMul V0.2D,V0.2D,V2.2D *)
          .Long 0x6E63DC21  (* FMul V1.2D,V1.2D,V3.2D *)
          LdR X0, My_Result
          .Long 0x6E61D400  (* FAddP V0.2D,V0.2D,V1.2D *)
          .Long 0x7E70D800  (* FAddP D0,V0.2D *)
         {$EndIf}
          StR D0, [ X0 ]
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3', 'D0' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Cross product.

    As previously defined.

***************************************)

   (* This normal version of Cross Product *)
    Procedure Cross_Product_Normal( Var U, V, Normal: Vector_3D_Type );
      Const
        Title = 'Cross_Product_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y );
        Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z );
        Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X );
        Normal.W := 0.0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Cross Product *)
    Procedure Cross_Product_Single( Var U, V, Normal: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, U
        Mov ESi, V
        Mov EAx, Normal
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FSubP
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        Mov EDi, U
        Mov ESi, V
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FMul dword ptr [ ESi ].Vector_3D_Type.Z
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FMul dword ptr [ ESi ].Vector_3D_Type.Y
        FSubP
        FLd dword ptr [ EDi ].Vector_3D_Type.Z
        FMul dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FMul dword ptr [ ESi ].Vector_3D_Type.Z
        FSubP
        FLd dword ptr [ EDi ].Vector_3D_Type.X
        FMul dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi ].Vector_3D_Type.Y
        FMul dword ptr [ ESi ].Vector_3D_Type.X
        FSubP
        Mov EDi, Normal
        FldZ
        FStP dword ptr [ EDi ].Vector_3D_Type.W
        FStP dword ptr [ EDi ].Vector_3D_Type.Z
        FStP dword ptr [ EDi ].Vector_3D_Type.Y
        FStP dword ptr [ EDi ].Vector_3D_Type.X
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, U
        LDs Si, V
        FLd dword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd dword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd dword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.X
        FLd dword ptr [ Es:Di ].Vector_3D_Type.X
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd dword ptr [ Es:Di ].Vector_3D_Type.X
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd dword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.X
        LEs Di, Normal
        FSubP
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
        FSubP
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
        FSubP
        FStP dword ptr [ Es:Di ].Vector_3D_Type.X
        FldZ
        FStP dword ptr [ Es:Di ].Vector_3D_Type.W
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, U
          Mov RSi, V
          FLd dword ptr [ RAx ].Vector_3D_Type.Y
          FMul dword ptr [ RSi ].Vector_3D_Type.Z
          FLd dword ptr [ RAx ].Vector_3D_Type.Z
          FMul dword ptr [ RSi ].Vector_3D_Type.Y
          FSubP
          FLd dword ptr [ RAx ].Vector_3D_Type.Z
          FMul dword ptr [ RSi ].Vector_3D_Type.X
          FLd dword ptr [ RAx ].Vector_3D_Type.X
          FMul dword ptr [ RSi ].Vector_3D_Type.Z
          FSubP
          FLd dword ptr [ RAx ].Vector_3D_Type.X
          FMul dword ptr [ RSi ].Vector_3D_Type.Y
          FLd dword ptr [ RAx ].Vector_3D_Type.Y
          FMul dword ptr [ RSi ].Vector_3D_Type.X
          FSubP
          Mov RAx, Normal
          FldZ
          FStP dword ptr [ RAx ].Vector_3D_Type.W
          FStP dword ptr [ RAx ].Vector_3D_Type.Z
          FStP dword ptr [ RAx ].Vector_3D_Type.Y
          FStP dword ptr [ RAx ].Vector_3D_Type.X
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, U
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R0, Vector_3D_Type.Y ]
          LdFS F2, [ R0 ,Vector_3D_Type.Z ]
          LdR R0, V
          LdFS F3, [ R0, Vector_3D_Type.X ]
          LdFS F4, [ R0, Vector_3D_Type.Y ]
          LdFS F5, [ R0, Vector_3D_Type.Z ]
          LdR R0, Normal
         (* Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y ) *)
          MuFD F6, F1, F5
          MuFD F7, F2, F4
          SuFD F6, F6, F7
          StFS F6, [ R0, Vector_3D_Type.X ]
         (* Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z ) *)
          MuFD F6, F2, F3
          MuFD F7, F0, F5
          SuFD F6, F6, F7
          StFS F6, [ R0, Vector_3D_Type.Y ]
         (* Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X ) *)
          MuFD F6, F0, F4
          MuFD F7, F1, F3
          SuFD F6, F6, F7
          StFS F6, [ R0, Vector_3D_Type.Z ]
         (* Normal.W := 0.0 *)
          SuFD F7, F7, F7
          StFS F7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, U
          LdR R1, V
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FLdD D6, [ R1, Vector_3D_Type.X ]
          FLdD D7, [ R1, Vector_3D_Type.Z ]
          LdR R0, Normal
         (* Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y ) *)
          FMulS S0, S9, S14
         (* Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z ) *)
          FMulS S1, S10, S12
         (* Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X ) *)
          FMulS S2, S8, S13
          FNMAcS S0, S10, S13
          FNMAcS S1, S8, S14
          FNMAcS S2, S9, S12
         (* Normal.W := 0.0 *)
          FSubS S3, S11, S11
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y );
        Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z );
        Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X );
        Normal.W := 0.0;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, U
          LdR X1, V
          LdP S4, S5, [ X0, Vector_3D_Type.X ]
          LdR S6, [ X0, Vector_3D_Type.Z ]
          LdP S7, S8, [ X1, Vector_3D_Type.X ]
          LdR S9, [ X1, Vector_3D_Type.Z ]
          LdR X0, Normal
         (* Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y ) *)
          FMul S0, S5, S9
         (* Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z ) *)
          FMul S1, S6, S7
         (* Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X ) *)
          FMul S2, S4, S8
          FMSub S0, S6, S8, S0
          FMSub S1, S4, S9, S1
          FMSub S2, S5, S7, S2
         (* Normal.W := 0.0 *)
          FSub S3, S3, S3
          StP S0, S1, [ X0, Vector_3D_Type.X ]
          StP S2, S3, [ X0, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7', 'S8', 'S9' ];
       {$Else}
        Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y );
        Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z );
        Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X );
        Normal.W := 0.0;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version of Cross Product *)
    Procedure Cross_Product_Double( Var U, V, Normal: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, U
        Mov ESi, V
        Mov EAx, Normal
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FSubP
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        Mov EDi, U
        Mov ESi, V
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FMul qword ptr [ ESi ].Vector_3D_Type.Z
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FMul qword ptr [ ESi ].Vector_3D_Type.Y
        FSubP
        FLd qword ptr [ EDi ].Vector_3D_Type.Z
        FMul qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FMul qword ptr [ ESi ].Vector_3D_Type.Z
        FSubP
        FLd qword ptr [ EDi ].Vector_3D_Type.X
        FMul qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi ].Vector_3D_Type.Y
        FMul qword ptr [ ESi ].Vector_3D_Type.X
        FSubP
        Mov EDi, Normal
        FldZ
        FStP qword ptr [ EDi ].Vector_3D_Type.W
        FStP qword ptr [ EDi ].Vector_3D_Type.Z
        FStP qword ptr [ EDi ].Vector_3D_Type.Y
        FStP qword ptr [ EDi ].Vector_3D_Type.X
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, U
        LDs Si, V
        FLd qword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd qword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd qword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.X
        FLd qword ptr [ Es:Di ].Vector_3D_Type.X
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd qword ptr [ Es:Di ].Vector_3D_Type.X
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd qword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.X
        LEs Di, Normal
        FSubP
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
        FSubP
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
        FSubP
        FStP qword ptr [ Es:Di ].Vector_3D_Type.X
        FldZ
        FStP qword ptr [ Es:Di ].Vector_3D_Type.W
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_Double starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, U
          Mov RSi, V
          FLd qword ptr [ RAx ].Vector_3D_Type.Y
          FMul qword ptr [ RSi ].Vector_3D_Type.Z
          FLd qword ptr [ RAx ].Vector_3D_Type.Z
          FMul qword ptr [ RSi ].Vector_3D_Type.Y
          FSubP
          FLd qword ptr [ RAx ].Vector_3D_Type.Z
          FMul qword ptr [ RSi ].Vector_3D_Type.X
          FLd qword ptr [ RAx ].Vector_3D_Type.X
          FMul qword ptr [ RSi ].Vector_3D_Type.Z
          FSubP
          FLd qword ptr [ RAx ].Vector_3D_Type.X
          FMul qword ptr [ RSi ].Vector_3D_Type.Y
          FLd qword ptr [ RAx ].Vector_3D_Type.Y
          FMul qword ptr [ RSi ].Vector_3D_Type.X
          FSubP
          Mov RAx, Normal
          FldZ
          FStP qword ptr [ RAx ].Vector_3D_Type.W
          FStP qword ptr [ RAx ].Vector_3D_Type.Z
          FStP qword ptr [ RAx ].Vector_3D_Type.Y
          FStP qword ptr [ RAx ].Vector_3D_Type.X
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, U
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R0, Vector_3D_Type.Y ]
          LdFD F2, [ R0, Vector_3D_Type.Z ]
          LdR R0, V
          LdFD F3, [ R0, Vector_3D_Type.X ]
          LdFD F4, [ R0, Vector_3D_Type.Y ]
          LdFD F5, [ R0, Vector_3D_Type.Z ]
          LdR R0, Normal
         (* Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y ) *)
          MuFD F6, F1, F5
          MuFD F7, F2, F4
          SuFD F6, F6, F7
          StFD F6, [ R0, Vector_3D_Type.X ]
         (* Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z ) *)
          MuFD F6, F2, F3
          MuFD F7, F0, F5
          SuFD F6, F6, F7
          StFD F6, [ R0, Vector_3D_Type.Y ]
         (* Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X ) *)
          MuFD F6, F0, F4
          MuFD F7, F1, F3
          SuFD F6, F6, F7
          StFD F6, [ R0, Vector_3D_Type.Z ]
         (* Normal.W := 0.0 *)
          SuFD F7, F7, F7
          StFD F7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, U
          LdR R1, V
          FLdD D7, [ R0, Vector_3D_Type.X ]
          FLdD D8, [ R0, Vector_3D_Type.Y ]
          FLdD D9, [ R0, Vector_3D_Type.Z ]
          FLdD D4, [ R1, Vector_3D_Type.X ]
          FLdD D5, [ R1, Vector_3D_Type.Y ]
          FLdD D6, [ R1, Vector_3D_Type.Z ]
          LdR R0, Normal
         (* Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y ) *)
          FMulD D0, D8, D6
         (* Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z ) *)
          FMulD D1, D9, D4
         (* Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X ) *)
          FMulD D2, D7, D5
          FNMAcD D0, D9, D5
          FNMAcD D1, D7, D6
          FNMAcD D2, D8, D4
         (* Normal.W := 0.0 *)
          FSubD D3, D0, D0
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Y ]
          FStD D2, [ R0, Vector_3D_Type.Z ]
          FStD D3, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
       {$Else}
        Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y );
        Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z );
        Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X );
        Normal.W := 0.0;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, U
          LdR X1, V
          LdR X2, Normal
          LdP D4, D5, [ X0, Vector_3D_Type.X ]
          LdR D6, [ X0, Vector_3D_Type.Z ]
          LdP D7, D8, [ X1, Vector_3D_Type.X ]
          LdR D9, [ X1, Vector_3D_Type.Z ]
         (* Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y ) *)
          FMul D0, D5, D9
         (* Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z ) *)
          FMul D1, D6, D7
         (* Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X ) *)
          FMul D2, D4, D8
          FMSub D0, D6, D8, D0
          FMSub D1, D4, D9, D1
          FMSub D2, D5, D7, D2
         (* Normal.W := 0.0 *)
          FSub D3, D3, D3
          StP D0, D1, [ X2, Vector_3D_Type.X ]
          StP D2, D3, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
       {$Else}
        Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y );
        Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z );
        Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X );
        Normal.W := 0.0;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_Double finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Cross Product *)
    Procedure Cross_Product_Extended( Var U, V, Normal: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, U
        Mov ESi, V
        Mov EAx, Normal
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FSubP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        Mov EDi, U
        Mov ESi, V
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FSubP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FSubP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FLd tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FSubP
        Mov EDi, Normal
        FldZ
        FStP tbyte ptr [ EDi ].Vector_3D_Type.W
        FStP tbyte ptr [ EDi ].Vector_3D_Type.Z
        FStP tbyte ptr [ EDi ].Vector_3D_Type.Y
        FStP tbyte ptr [ EDi ].Vector_3D_Type.X
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LEs Di, U
        LDs Si, V
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FMulP
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FMulP
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FMulP
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FMulP
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FMulP
        FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FMulP
        LEs Di, Normal
        FSubP
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FSubP
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FSubP
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FldZ
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, U
          Mov RSi, V
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FMulP
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FMulP
          FSubP
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FMulP
          FLd tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FMulP
          FSubP
          FLd tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FMulP
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FMulP
          FSubP
          Mov RAx, Normal
          FldZ
          FStP tbyte ptr [ RAx ].Vector_3D_Type.W
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Z
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Y
          FStP tbyte ptr [ RAx ].Vector_3D_Type.X
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
        Normal.X := ( U.Y * V.Z ) - ( U.Z * V.Y );
        Normal.Y := ( U.Z * V.X ) - ( U.X * V.Z );
        Normal.Z := ( U.X * V.Y ) - ( U.Y * V.X );
        Normal.W := 0.0;
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version of Cross Product *)
    Procedure Cross_Product_3DNow_Single( Var U, V, Normal: Vector_3D_Type ); Far;
     {$IfDef AMD64}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_3DNow_Single starting' );
       {$EndIf}
        Asm
          Mov RAx, U
          MovQ MM0, [ RAx ].Vector_3D_Type.X
          MovQ MM1, [ RAx ].Vector_3D_Type.Y
          MovD MM2, dword ptr [ RAx ].Vector_3D_Type.Z
          MovD MM3, dword ptr [ RAx ].Vector_3D_Type.X
          Mov RAx, V
          PFMul MM0, [ RAx ].Vector_3D_Type.Y
          PFMul MM1, [ RAx ].Vector_3D_Type.X
          PFMul MM2, [ RAx ].Vector_3D_Type.X
          PFMul MM3, [ RAx ].Vector_3D_Type.Z
          Mov RAx, Normal
          PFSub MM0, MM1
          MovQ [ RAx ].Vector_3D_Type.Z, MM0
          Mov EBx, dword ptr [ RAx ].Vector_3D_Type.W
          PFSub MM2, MM3
          Mov dword ptr [ RAx ].Vector_3D_Type.X, EBx
          MovD dword ptr [ RAx ].Vector_3D_Type.Y, MM2
          FEMMS
        End [ 'RAx', 'RBx', 'MM0', 'MM1', 'MM2', 'MM3' ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_3DNow_Single finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov EDi, U
        Mov ESi, V
        Db $0F, $6F, $07                  { MovQ MM0,[EDi].Vector_3D_Type.X }
        Db $0F, $6F, $4F, $04             { MovQ MM1,[EDi].Vector_3D_Type.Y }
        Db $0F, $0F, $46, $04, $B4        { PFMul MM0,[ESi].Vector_3D_Type.Y }
        Db $0F, $6E, $57, $08             { MovD MM2,[EDi].Vector_3D_Type.Z }
        Db $0F, $0F, $0E, $B4             { PFMul MM1,[ESi].Vector_3D_Type.X }
        Db $0F, $6E, $1F                  { MovD MM3,[EDi].Vector_3D_Type.X }
        Mov EDi, Normal
        Db $0F, $0F, $C1, $9A             { PFSub MM0,MM1 }
        Db $0F, $0F, $16, $B4             { PFMul MM2,[ESi].Vector_3D_Type.X }
        Db $0F, $7F, $47, $08             { MovQ [EDi].Vector_3D_Type.Z,MM0 }
        Db $0F, $0F, $5E, $08, $B4        { PFMul MM3,[ESi].Vector_3D_Type.Z }
        Mov EBx, [ EDi ].Vector_3D_Type.W
        Db $0F, $0F, $D3, $9A             { PFSub MM2,MM3 }
        Mov [ EDi ].Vector_3D_Type.X, EBx
        Db $0F, $7E, $57, $04             { MovD [EDi].Vector_3D_Type.Y,MM2 }
        Dw $0E0F
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push EBx
          Push EDi
          Push ESi
          Mov EDi, U
          Mov ESi, V
          Db $0F, $6F, $07                            { MovQ MM0,[EDi].Vector_3D_Type.X }
          Db $0F, $6F, $4F, 4                         { MovQ MM1,[EDi].Vector_3D_Type.Y }
          Db $0F, $0F, $46, 4, $B4                    { PFMul MM0,[ESi].Vector_3D_Type.Y }
          Db $0F, $6E, $57, 8                         { MovD MM2,[EDi].Vector_3D_Type.Z }
          Db $0F, $0F, $0E, $B4                       { PFMul MM1,[ESi].Vector_3D_Type.X }
          Db $0F, $6E, $1F                            { MovD MM3,[EDi].Vector_3D_Type.X }
          Mov EDi, Normal
          Db $0F, $0F, $C1, $9A                       { PFSub MM0,MM1 }
          Db $0F, $0F, $16, $B4                       { PFMul MM2,[ESi].Vector_3D_Type.X }
          Db $0F, $7F, $47, 8                         { MovQ [EDi].Vector_3D_Type.Z,MM0 }
          Db $0F, $0F, $5E, 8, $B4                    { PFMul MM3,[ESi].Vector_3D_Type.Z }
          Mov EBx, dword ptr [ EDi ].Vector_3D_Type.W
          Db $0F, $0F, $D3, $9A                       { PFSub MM2,MM3 }
          Mov dword ptr [ EDi ].Vector_3D_Type.X, EBx
          Db $0F, $7E, $57, 4                         { MovD [EDi].Vector_3D_Type.Y,MM2 }
          Dw FEMMS
          Pop ESi
          Pop EDi
          Pop EBx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_3DNow_Single starting' );
       {$EndIf}
       { This should never get called }
        RunError( Invalid_Function );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cross_Product_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

   (* The SSE single precision version of Cross Product *)  {SSE=2}
    Procedure Cross_Product_SSE_Single( Var U, V, Normal: Vector_3D_Type ); Far;
      Const
        Title = 'Cross_Product_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R9, V
          Mov R8, U
          MovUPS Xmm1, [ R9 ]
          MovUPS Xmm0, [ R8 ]
          Mov R9, Normal
          PShufD Xmm3, Xmm1, $D2
          PShufD Xmm2, Xmm1, $C9
          MulPS Xmm3, Xmm0
          MulPS Xmm2, Xmm0
          PShufD Xmm4, Xmm3, $C9
          SubPS Xmm2, Xmm4
          PShufD Xmm3, Xmm2, $C9
          MovUPS [ R9 ], Xmm3
        End [ 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, U
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ EAx ]
          Mov EAx, V
          MovUPS Xmm1, [ EAx ]
          Mov EAx, Normal
          PShufD Xmm3, Xmm1, $D2
          PShufD Xmm2, Xmm1, $C9
          MulPS Xmm3, Xmm0
          MulPS Xmm2, Xmm0
          PShufD Xmm4, Xmm3, $C9
          SubPS Xmm2, Xmm4
          PShufD Xmm3, Xmm2, $C9
          MovUPS [ EAx ], Xmm3
         {$Else}
          Db $0F, $10, $00            { MovUPS Xmm0,[EAx] }
          Mov EAx, V
          Db $0F, $10, $08            { MovUPS Xmm1,[EAx] }
          Mov EAx, Normal
          Db $66, $0F, $70, $D9, $D2  { PShufD Xmm3,Xmm1,$D2 }
          Db $66, $0F, $70, $D1, $C9  { PShufD Xmm2,Xmm1,$C9 }
          Db $0F, $59, $D8            { MulPS Xmm3,Xmm0 }
          Db $0F, $59, $D0            { MulPS Xmm2,Xmm0 }
          Db $66, $0F, $70, $E3, $C9  { PShufD Xmm4,Xmm3,$C9 }
          Db $0F, $5C, $D4            { SubPS Xmm2,Xmm4 }
          Db $66, $0F, $70, $DA, $C9  { PShufD Xmm3,Xmm2,$C9 }
          Db $0F, $11, $18            { MovUPS [EAx],Xmm3 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Cross Product *)  {SSE=2}
    Procedure Cross_Product_SSE_Double( Var U, V, Normal: Vector_3D_Type ); Far;
      Const
        Title = 'Cross_Product_SSE_Double';
      Begin
{Revised}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, U
          Mov R9, V
          MovUPD Xmm0, [ R8 ].Vector_3D_Type.X
          MovUPD Xmm1, [ R8 ].Vector_3D_Type.Y
          MovSD Xmm2, [ R8 ].Vector_3D_Type.Z
          MovUPD Xmm3, [ R9 ].Vector_3D_Type.X
          MovUPD Xmm4, [ R9 ].Vector_3D_Type.Y
          MovSD Xmm5, [ R9 ].Vector_3D_Type.Z
          Mov R8, Normal
          MovSD Xmm6, Xmm0
          MulPD Xmm1, Xmm3
          MulPD Xmm0, Xmm4
          MulSD Xmm2, Xmm3
          MulSD Xmm6, Xmm5
          XOrPD Xmm3, Xmm3
          SubPD Xmm0, Xmm1
          SubSD Xmm2, Xmm6
          MovHPD [ R8 ].Vector_3D_Type.X, Xmm0
          MovSD [ R8 ].Vector_3D_Type.Y, Xmm2
          MovSD [ R8 ].Vector_3D_Type.Z, Xmm0
          MovSD [ R8 ].Vector_3D_Type.W, Xmm3
        End [ 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EDi
          Push ESi
          Mov EDi, U
          Mov ESi, V
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EDi ].Vector_3D_Type.X
          MovUPD Xmm1, [ EDi ].Vector_3D_Type.Y
          MovSD Xmm2, [ EDi ].Vector_3D_Type.Z
          MovUPD Xmm3, [ ESi ].Vector_3D_Type.X
          MovUPD Xmm4, [ ESi ].Vector_3D_Type.Y
          MovSD Xmm5, [ ESi ].Vector_3D_Type.Z
          Mov EDi, Normal
          MovSD Xmm6, Xmm0
          MulPD Xmm1, Xmm3
          MulPD Xmm0, Xmm4
          MulSD Xmm2, Xmm3
          MulSD Xmm6, Xmm5
          XOr Xmm7, Xmm7
          SubPD Xmm0, Xmm1
          SubSD Xmm2, Xmm6
          MovSD [ EDi ].Vector_3D_Type.W, Xmm7
          MovHPD [ EDi ].Vector_3D_Type.X, Xmm0
          MovSD [ EDi ].Vector_3D_Type.Y, Xmm2
          MovSD [ EDi ].Vector_3D_Type.Z, Xmm0
         {$Else}
          Db $66, $0F, $10, $07      { MovUPD Xmm0,[EDi].Vector_3D_Type.X }
          Db $66, $0F, $10, $4F, 8   { MovUPD Xmm1,[EDi].Vector_3D_Type.Y }
          Db $66, $0F, $10, $57, 16  { MovUPD Xmm2,[EDi].Vector_3D_Type.Z }
          Db $66, $0F, $10, $1E      { MovUPD Xmm3,[ESi].Vector_3D_Type.X }
          Db $66, $0F, $10, $66, 8   { MovUPD Xmm4,[ESi].Vector_3D_Type.Y }
          Db $F2, $0F, $10, $6E, 16  { MovSD Xmm5,[ ESi ].Vector_3D_Type.Z }
          Mov EDi, Normal
          Db $F2, $0F, $10, $F0      { MovSD Xmm6,Xmm0 }
          Db $66, $0F, $59, $CB      { MulPD Xmm1,Xmm3 }
          Db $66, $0F, $59, $C4      { MulPD Xmm0,Xmm4 }
          Db $66, $0F, $59, $D3      { MulSD Xmm2,Xmm3 }
          Db $66, $0F, $59, $F5      { MulSD Xmm6,Xmm5 }
          Db $66, $0F, $57, $FF      { XOrPD Xmm7,Xmm7 }
          Db $66, $0F, $5C, $C1      { SubPD Xmm0,Xmm1 }
          Db $66, $0F, $5C, $D6      { SubSD Xmm2, Xmm6 }
          Db $F2, $0F, $11, $7F, 24  { MovSD [ EDi ].Vector_3D_Type.W, Xmm7 }
          Db $66, $0F, $17, $07      { MovHPD [EDi].Vector_3D_Type.X, Xmm0 }
          Db $F2, $0F, $11, $57, 8   { MovSD [EDi].Vector_3D_Type.Y, Xmm2 }
          Db $F2, $0F, $11, $47, 16  { MovSD [ EDi ].Vector_3D_Type.Z, Xmm0 }
         {$EndIf}
          Pop ESi
          Pop EDi
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
{Revised}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Matrix Identity.

    As previously defined.

***************************************)

    Procedure Matrix_Identity( Var A: Matrix_4x4 );
      Const
        Title = 'Matrix_Identity';
        Identity_Matrix: Matrix_4x4 = ( ( 1.0, 0.0, 0.0, 0.0 ),
                                        ( 0.0, 1.0, 0.0, 0.0 ),
                                        ( 0.0, 0.0, 1.0, 0.0 ),
                                        ( 0.0, 0.0, 0.0, 1.0 ) );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        A := Identity_Matrix;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Matrix Multiply.

    As previously defined.

***************************************)

   (* The normal version of matrix multiply *)
    Procedure Matrix_Multiply_Normal( Var A, B, My_Result: Matrix_4x4 );
      Const
        Title = 'Matrix_Multiply_Normal';
      Var
        A_Remap: Remap_Matrix absolute A;
        B_Remap: Remap_Matrix absolute B;
        R_Remap: Remap_Matrix absolute My_Result;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfNDef Optimize}
       { First row }
        My_Result[ 0, 0 ] := A[ 0, 0 ] * B[ 0, 0 ] + A[ 0, 1 ] * B[ 1, 0 ] + A[ 0, 2 ] * B[ 2, 0 ] + A[ 0, 3 ] * B[ 3, 0 ];
        My_Result[ 0, 1 ] := A[ 0, 0 ] * B[ 0, 1 ] + A[ 0, 1 ] * B[ 1, 1 ] + A[ 0, 2 ] * B[ 2, 1 ] + A[ 0, 3 ] * B[ 3, 1 ];
        My_Result[ 0, 2 ] := A[ 0, 0 ] * B[ 0, 2 ] + A[ 0, 1 ] * B[ 1, 2 ] + A[ 0, 2 ] * B[ 2, 2 ] + A[ 0, 3 ] * B[ 3, 2 ];
        My_Result[ 0, 3 ] := A[ 0, 0 ] * B[ 0, 3 ] + A[ 0, 1 ] * B[ 1, 3 ] + A[ 0, 2 ] * B[ 2, 3 ] + A[ 0, 3 ] * B[ 3, 3 ];
       { Second row }
        My_Result[ 1, 0 ] := A[ 1, 0 ] * B[ 0, 0 ] + A[ 1, 1 ] * B[ 1, 0 ] + A[ 1, 2 ] * B[ 2, 0 ] + A[ 1, 3 ] * B[ 3, 0 ];
        My_Result[ 1, 1 ] := A[ 1, 0 ] * B[ 0, 1 ] + A[ 1, 1 ] * B[ 1, 1 ] + A[ 1, 2 ] * B[ 2, 1 ] + A[ 1, 3 ] * B[ 3, 1 ];
        My_Result[ 1, 2 ] := A[ 1, 0 ] * B[ 0, 2 ] + A[ 1, 1 ] * B[ 1, 2 ] + A[ 1, 2 ] * B[ 2, 2 ] + A[ 1, 3 ] * B[ 3, 2 ];
        My_Result[ 1, 3 ] := A[ 1, 0 ] * B[ 0, 3 ] + A[ 1, 1 ] * B[ 1, 3 ] + A[ 1, 2 ] * B[ 2, 3 ] + A[ 1, 3 ] * B[ 3, 3 ];
       { Third row }
        My_Result[ 2, 0 ] := A[ 2, 0 ] * B[ 0, 0 ] + A[ 2, 1 ] * B[ 1, 0 ] + A[ 2, 2 ] * B[ 2, 0 ] + A[ 2, 3 ] * B[ 3, 0 ];
        My_Result[ 2, 1 ] := A[ 2, 0 ] * B[ 0, 1 ] + A[ 2, 1 ] * B[ 1, 1 ] + A[ 2, 2 ] * B[ 2, 1 ] + A[ 2, 3 ] * B[ 3, 1 ];
        My_Result[ 2, 2 ] := A[ 2, 0 ] * B[ 0, 2 ] + A[ 2, 1 ] * B[ 1, 2 ] + A[ 2, 2 ] * B[ 2, 2 ] + A[ 2, 3 ] * B[ 3, 2 ];
        My_Result[ 2, 3 ] := A[ 2, 0 ] * B[ 0, 3 ] + A[ 2, 1 ] * B[ 1, 3 ] + A[ 2, 2 ] * B[ 2, 3 ] + A[ 2, 3 ] * B[ 3, 3 ];
       { Forth row }
        My_Result[ 3, 0 ] := A[ 3, 0 ] * B[ 0, 0 ] + A[ 3, 1 ] * B[ 1, 0 ] + A[ 3, 2 ] * B[ 2, 0 ] + A[ 3, 3 ] * B[ 3, 0 ];
        My_Result[ 3, 1 ] := A[ 3, 0 ] * B[ 0, 1 ] + A[ 3, 1 ] * B[ 1, 1 ] + A[ 3, 2 ] * B[ 2, 1 ] + A[ 3, 3 ] * B[ 3, 1 ];
        My_Result[ 3, 2 ] := A[ 3, 0 ] * B[ 0, 2 ] + A[ 3, 1 ] * B[ 1, 2 ] + A[ 3, 2 ] * B[ 2, 2 ] + A[ 3, 3 ] * B[ 3, 2 ];
        My_Result[ 3, 3 ] := A[ 3, 0 ] * B[ 0, 3 ] + A[ 3, 1 ] * B[ 1, 3 ] + A[ 3, 2 ] * B[ 3, 3 ] + A[ 3, 3 ] * B[ 3, 2 ];
       {$Else}
       { My_Result[ 0, 0 ] := A[ 0, 0 ] * B[ 0, 0 ] + A[ 0, 1 ] * B[ 1, 0 ] + A[ 0, 2 ] * B[ 2, 0 ] }
        R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                            A_Remap.Value0x1 * B_Remap.Value1x0 +
                            A_Remap.Value0x2 * B_Remap.Value2x0;
       { My_Result[ 0, 1 ] := A[ 0, 0 ] * B[ 0, 1 ] + A[ 0, 1 ] * B[ 1, 1 ] + A[ 0, 2 ] * B[ 2, 1 ] }
        R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                            A_Remap.Value0x1 * B_Remap.Value1x1 +
                            A_Remap.Value0x2 * B_Remap.Value2x1;
       { My_Result[ 0, 2 ] := A[ 0, 0 ] * B[ 0, 2 ] + A[ 0, 1 ] * B[ 1, 2 ] + A[ 0, 2 ] * B[ 2, 2 ] }
        R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                            A_Remap.Value0x1 * B_Remap.Value1x2 +
                            A_Remap.Value0x2 * B_Remap.Value2x2;
       { My_Result[ 0, 3 ] := 0.0 }
        R_Remap.Value0x3 := 0.0;
       { My_Result[ 1, 0 ] := A[ 1, 0 ] * B[ 0, 0 ] + A[ 1, 1 ] * B[ 1, 0 ] + A[ 1, 2 ] * B[ 2, 0 ] }
        R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                            A_Remap.Value1x1 * B_Remap.Value1x0 +
                            A_Remap.Value1x2 * B_Remap.Value2x0;
       { My_Result[ 1, 1 ] := A[ 1, 0 ] * B[ 0, 1 ] + A[ 1, 1 ] * B[ 1, 1 ] + A[ 1, 2 ] * B[ 2, 1 ] }
        R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                            A_Remap.Value1x1 * B_Remap.Value1x1 +
                            A_Remap.Value1x2 * B_Remap.Value2x1;
       { My_Result[ 1, 2 ] := A[ 1, 0 ] * B[ 0, 2 ] + A[ 1, 1 ] * B[ 1, 2 ] + A[ 1, 2 ] * B[ 2, 2 ] }
        R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                            A_Remap.Value1x1 * B_Remap.Value1x2 +
                            A_Remap.Value1x2 * B_Remap.Value2x2;
       { My_Result[ 1, 3 ] := 0.0 }
        R_Remap.Value1x3 := 0.0;
       { My_Result[ 2, 0 ] := A[ 2, 0 ] * B[ 0, 0 ] + A[ 2, 1 ] * B[ 1, 0 ] + A[ 2, 2 ] * B[ 2, 0 ] }
        R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                            A_Remap.Value2x1 * B_Remap.Value1x0 +
                            A_Remap.Value2x2 * B_Remap.Value2x0;
       { My_Result[ 2, 1 ] := A[ 2, 0 ] * B[ 0, 1 ] + A[ 2, 1 ] * B[ 1, 1 ] + A[ 2, 2 ] * B[ 2, 1 ] }
        R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                            A_Remap.Value2x1 * B_Remap.Value1x1 +
                            A_Remap.Value2x2 * B_Remap.Value2x1;
       { My_Result[ 2, 2 ] := A[ 2, 0 ] * B[ 0, 2 ] + A[ 2, 1 ] * B[ 1, 2 ] + A[ 2, 2 ] * B[ 2, 2 ] }
        R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                            A_Remap.Value2x1 * B_Remap.Value1x2 +
                            A_Remap.Value2x2 * B_Remap.Value2x2;
       { My_Result[ 2, 3 ] := 0.0 }
        R_Remap.Value2x3 := 0.0;
       { My_Result[ 3, 0 ] := A[ 3, 0 ] * B[ 0, 0 ] + A[ 3, 1 ] * B[ 1, 0 ] + A[ 3, 2 ] * B[ 2, 0 ] + B[ 3, 0 ] }
        R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                            A_Remap.Value3x1 * B_Remap.Value1x0 +
                            A_Remap.Value3x2 * B_Remap.Value2x0 +
                            B_Remap.Value3x0;
       { My_Result[ 3, 1 ] := A[ 3, 0 ] * B[ 0, 1 ] + A[ 3, 1 ] * B[ 1, 1 ] + A[ 3, 2 ] * B[ 2, 1 ] + B[ 3, 1 ] }
        R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                            A_Remap.Value3x1 * B_Remap.Value1x1 +
                            A_Remap.Value3x2 * B_Remap.Value2x1 +
                            B_Remap.Value3x1;
       { My_Result[ 3, 2 ] := A[ 3, 0 ] * B[ 0, 2 ] + A[ 3, 1 ] * B[ 1, 2 ] + A[ 3, 2 ] * B[ 2, 2 ] + B[ 3, 2 ] }
        R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                            A_Remap.Value3x1 * B_Remap.Value1x2 +
                            A_Remap.Value3x2 * B_Remap.Value2x2 +
                            B_Remap.Value3x2;
       { My_Result[ 3, 3 ] := 0.0; }
        R_Remap.Value3x3 := 0.0;
       {$EndIf} {Optimize}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_Single( Var A, B, My_Result: Matrix_4x4 ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
       { First row, First element }
        FLd dword ptr [ ESi ]
        FLd dword ptr [ EDi ]
        FMulP
        Mov EAx, My_Result
        FLd dword ptr [ ESi + 4 ]
        FLd dword ptr [ EDi + 16 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 8 ]
        FLd dword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx ]
       { First row, second element }
        FLd dword ptr [ ESi ]
        FLd dword ptr [ EDi + 4 ]
        FMulP
        FLd dword ptr [ ESi + 4 ]
        FLd dword ptr [ EDi + 20 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 8 ]
        FLd dword ptr [ EDi + 36 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 4 ]
       { First row, Third element }
        FLd dword ptr [ ESi ]
        FLd dword ptr [ EDi + 8 ]
        FMulP
        FLd dword ptr [ ESi + 4 ]
        FLd dword ptr [ EDi + 24 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 8 ]
        FLd dword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 8 ]
       { First row, forth element }
        FldZ
        FStP dword ptr [ EAx + 12 ]
       { Second row, first element }
        FLd dword ptr [ ESi + 16 ]
        FLd dword ptr [ EDi ]
        FMulP
        FLd dword ptr [ ESi + 20 ]
        FLd dword ptr [ EDi + 16 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 24 ]
        FLd dword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 16 ]
       { Second row, Second element }
        FLd dword ptr [ ESi + 16 ]
        FLd dword ptr [ EDi + 4 ]
        FMulP
        FLd dword ptr [ ESi + 20 ]
        FLd dword ptr [ EDi + 20 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 24 ]
        FLd dword ptr [ EDi + 36 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 20 ]
       { Second row, Third element }
        FLd dword ptr [ ESi + 16 ]
        FLd dword ptr [ EDi + 8 ]
        FMulP
        FLd dword ptr [ ESi + 20 ]
        FLd dword ptr [ EDi + 24 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 24 ]
        FLd dword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 24 ]
       { Second row, Forth element }
        FldZ
        FStP dword ptr [ EAx + 28 ]
       { Third row, First element }
        FLd dword ptr [ ESi + 32 ]
        FLd dword ptr [ EDi ]
        FMulP
        FLd dword ptr [ ESi + 36 ]
        FLd dword ptr [ EDi + 16 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 40 ]
        FLd dword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 32 ]
       { Third row, Second element }
        FLd dword ptr [ ESi + 32 ]
        FLd dword ptr [ EDi + 4 ]
        FMulP
        FLd dword ptr [ ESi + 36 ]
        FLd dword ptr [ EDi + 20 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 40 ]
        FLd dword ptr [ EDi + 36 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 36 ]
       { Third row, Third element }
        FLd dword ptr [ ESi + 32 ]
        FLd dword ptr [ EDi + 8 ]
        FMulP
        FLd dword ptr [ ESi + 36 ]
        FLd dword ptr [ EDi + 24 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 40 ]
        FLd dword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FStP dword ptr [ EAx + 40 ]
       { Third row, Forth element }
        FldZ
        FStP dword ptr [ EAx + 44 ]
       { Forth row, First element }
        FLd dword ptr [ ESi + 48 ]
        FLd dword ptr [ EDi ]
        FMulP
        FLd dword ptr [ ESi + 52 ]
        FLd dword ptr [ EDi + 16 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 56 ]
        FLd dword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FLd dword ptr [ EDi + 48 ]
        FAddP
        FStP dword ptr [ EAx + 48 ]
       { Forth row, Second element }
        FLd dword ptr [ ESi + 48 ]
        FLd dword ptr [ EDi + 4 ]
        FMulP
        FLd dword ptr [ ESi + 52 ]
        FLd dword ptr [ EDi + 20 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 56 ]
        FLd dword ptr [ EDi + 36 ]
        FMulP
        FAddP
        FLd dword ptr [ EDi + 52 ]
        FAddP
        FStP dword ptr [ EAx + 52 ]
       { Forth row, Third element }
        FLd dword ptr [ ESi + 48 ]
        FLd dword ptr [ EDi + 8 ]
        FMulP
        FLd dword ptr [ ESi + 52 ]
        FLd dword ptr [ EDi + 24 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi + 56 ]
        FLd dword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd dword ptr [ EDi + 56 ]
        FAddP
        FStP dword ptr [ EAx + 56 ]
       { Forth row, forth element }
        FLdZ
        FStP dword ptr [ EAx + 60 ]
        FWait
      End;
     {$Else}
      Asm
        Push ESi
        Push EDi
        Push EAx
        Mov ESi, A
        Mov EDi, B
       { First row, First element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x0
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value0x0
       { First row, second element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value0x1
       { First row, Third element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value0x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value0x2
       { First row, forth element }
        FldZ
        FStP dword ptr [ EAx ].Remap_Matrix.Value0x3
       { Second row, first element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value1x0
       { Second row, Second element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value1x1
       { Second row, Third element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value1x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value1x2
       { Second row, Forth element }
        FldZ
        FStP dword ptr [ EAx ].Remap_Matrix.Value1x3
       { Third row, First element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value2x0
       { Third row, Second element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value2x1
       { Third row, Third element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value2x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FStP dword ptr [ EAx ].Remap_Matrix.Value2x2
       { Third row, Forth element }
        FldZ
        FStP dword ptr [ EAx ].Remap_Matrix.Value2x3
       { Forth row, First element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FAdd dword ptr [ EDi ].Remap_Matrix.Value3x0
        FStP dword ptr [ EAx ].Remap_Matrix.Value3x0
       { Forth row, Second element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FAdd dword ptr [ EDi ].Remap_Matrix.Value3x1
        FStP dword ptr [ EAx ].Remap_Matrix.Value3x1
       { Forth row, Third element }
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x0
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x1
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ ESi ].Remap_Matrix.Value3x2
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FAdd dword ptr [ EDi ].Remap_Matrix.Value3x2
        FStP dword ptr [ EAx ].Remap_Matrix.Value3x2
       { Forth row, forth element }
        FLdZ
        FStP dword ptr [ EAx ].Remap_Matrix.Value3x3
        Pop EAx
        Pop EDi
        Pop ESi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
       { First row, First element }
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x0
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value0x0
       { First row, second element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x1
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value0x1
       { First row, Third element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x2
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value0x2
       { First row, forth element }
        FldZ
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value0x3
       { Second row, first element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x0
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value1x0
       { Second row, Second element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x1
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value1x1
       { Second row, Third element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x2
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value1x2
       { Second row, Forth element }
        FldZ
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value1x3
       { Third row, First element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x0
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value2x0
       { Third row, Second element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x1
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value2x1
       { Third row, Third element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x2
        LEs Di, My_Result
        FAddP
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value2x2
       { Third row, Forth element }
        FldZ
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value2x3
       { Forth row, First element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x0
        FAddP
        FAdd dword ptr [ Es:Di ].Remap_Matrix.Value3x0
        LEs Di, My_Result
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value3x0
       { Forth row, Second element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x1
        FAddP
        FAdd dword ptr [ Es:Di ].Remap_Matrix.Value3x1
        LEs Di, My_Result
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value3x1
       { Forth row, Third element }
        LEs Di, B
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x2
        FAddP
        FAdd dword ptr [ Es:Di ].Remap_Matrix.Value3x2
        LEs Di, My_Result
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value3x2
       { Forth row, forth element }
        FLdZ
        FStP dword ptr [ Es:Di ].Remap_Matrix.Value3x3
        Pop Ds
        FWait
      End;
     {$Else}
      Var
        A_Remap: Remap_Matrix absolute A;
        B_Remap: Remap_Matrix absolute B;
        R_Remap: Remap_Matrix absolute My_Result;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
         { First row, First element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x0
          Mov RAx, My_Result
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value0x0
         { First row, second element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value0x1
         { First row, Third element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value0x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value0x2
         { First row, forth element }
          FldZ
          FStP dword ptr [ RAx ].Remap_Matrix.Value0x3
         { Second row, first element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x0
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value1x0
         { Second row, Second element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value1x1
         { Second row, Third element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value1x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value1x2
         { Second row, Forth element }
          FldZ
          FStP dword ptr [ RAx ].Remap_Matrix.Value1x3
         { Third row, First element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x0
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value2x0
         { Third row, Second element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value2x1
         { Third row, Third element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value2x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FStP dword ptr [ RAx ].Remap_Matrix.Value2x2
         { Third row, Forth element }
          FldZ
          FStP dword ptr [ RAx ].Remap_Matrix.Value2x3
         { Forth row, First element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x0
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FAdd dword ptr [ RBx ].Remap_Matrix.Value3x0
          FStP dword ptr [ RAx ].Remap_Matrix.Value3x0
         { Forth row, Second element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FAdd dword ptr [ RBx ].Remap_Matrix.Value3x1
          FStP dword ptr [ RAx ].Remap_Matrix.Value3x1
         { Forth row, Third element }
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x0
          FMul dword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x1
          FMul dword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd dword ptr [ RSi ].Remap_Matrix.Value3x2
          FMul dword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FAdd dword ptr [ RBx ].Remap_Matrix.Value3x2
          FStP dword ptr [ RAx ].Remap_Matrix.Value3x2
         { Forth row, forth element }
          FLdZ
          FStP dword ptr [ RAx ].Remap_Matrix.Value3x3
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
         (* First row *)
          LdFS F0, [ R0, Remap_Matrix.Value0x0 ]
          LdFS F1, [ R0, Remap_Matrix.Value0x1 ]
          LdFS F2, [ R0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value0x1 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x3 := 0.0 *)
          SuFS F6, F6, F6
          StFS F6, [ R2, Remap_Matrix.Value0x3 ]
         (* Second row *)
          LdFS F0, [ R0, Remap_Matrix.Value1x0 ]
          LdFS F1, [ R0, Remap_Matrix.Value1x1 ]
          LdFS F2, [ R0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value1x1 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x3 := 0.0 *)
          SuFS F6, F6, F6
          StFS F6, [ R2, Remap_Matrix.Value1x3 ]
         (* Third row *)
          LdFS F0, [ R0, Remap_Matrix.Value2x0 ]
          LdFS F1, [ R0, Remap_Matrix.Value2x1 ]
          LdFS F2, [ R0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value2x1 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x3 := 0.0 *)
          SuFS F6, F6, F6
          StFS F6, [ R2, Remap_Matrix.Value2x3 ]
         (* Forth row *)
          LdFS F0, [ R0, Remap_Matrix.Value3x0 ]
          LdFS F1, [ R0, Remap_Matrix.Value3x1 ]
          LdFS F2, [ R0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          LdFS F7, [ R1, Remap_Matrix.Value3x0 ]
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          LdFS F7, [ R1, Remap_Matrix.Value3x1 ]
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value3x1 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          LdFS F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFS F6, F0, F3
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          LdFS F7, [ R1, Remap_Matrix.Value3x2 ]
          AdFS F6, F6, F7
          StFS F6, [ R2, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x3 := 0.0 *)
          SuFS F7, F7, F7
          StFS F7, [ R2, Remap_Matrix.Value3x3 ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
         (* First row *)
          FLdS S0, [ R0, Remap_Matrix.Value0x0 ]
          FLdS S1, [ R0, Remap_Matrix.Value0x1 ]
          FLdS S2, [ R0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x0 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x1 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value0x1 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x2 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x3 := 0.0 *)
          FSubS S6, S6, S6
          FStS S6, [ R2, Remap_Matrix.Value0x3 ]
         (* Second row *)
          FLdS S0, [ R0, Remap_Matrix.Value1x0 ]
          FLdS S1, [ R0, Remap_Matrix.Value1x1 ]
          FLdS S2, [ R0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x0 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x1 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value1x1 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x2 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x3 := 0.0 *)
          FSubS S6, S6, S6
          FStS S6, [ R2, Remap_Matrix.Value1x3 ]
         (* Third row *)
          FLdS S0, [ R0, Remap_Matrix.Value2x0 ]
          FLdS S1, [ R0, Remap_Matrix.Value2x1 ]
          FLdS S2, [ R0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x0 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x1 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value2x1 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x2 ]
          FMulS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x3 := 0.0 *)
          FSubS S6, S6, S6
          FStS S6, [ R2, Remap_Matrix.Value2x3 ]
         (* Forth row *)
          FLdS S0, [ R0, Remap_Matrix.Value3x0 ]
          FLdS S1, [ R0, Remap_Matrix.Value3x1 ]
          FLdS S2, [ R0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x0 ]
          FLdS S6, [ R1, Remap_Matrix.Value3x0 ]
          FMAcS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x1 ]
          FLdS S6, [ R1, Remap_Matrix.Value3x1 ]
          FMAcS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value3x1 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          FLdS S3, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x2 ]
          FLdS S6, [ R1, Remap_Matrix.Value3x2 ]
          FMAcS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x3 := 0.0 *)
          FSubS S6, S6, S6
          FStS S6, [ R2, Remap_Matrix.Value3x3 ]
        End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X2, My_Result
         (* First row *)
          LdP S0, S1, [ X0, Remap_Matrix.Value0x0 ]
          LdR S2, [ X0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          LdP S3, S4, [ X1, Remap_Matrix.Value0x0 ]
          LdP S5, S6, [ X1, Remap_Matrix.Value1x0 ]
          LdP S7, S8, [ X1, Remap_Matrix.Value2x0 ]
          FMul S9, S0, S3
          FMul S10, S0, S4
          FMAdd S9, S1, S5, S9
          FMAdd S10, S1, S6, S10
          FMAdd S9, S2, S7, S9
          FMAdd S10, S2, S8, S10
          StP S9, S10, [ X2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          LdR S3, [ X1, Remap_Matrix.Value0x2 ]
          LdR S4, [ X1, Remap_Matrix.Value1x2 ]
          LdR S5, [ X1, Remap_Matrix.Value2x2 ]
          FMul S6, S0, S3
          FMAdd S6, S1, S4, S6
          FMAdd S6, S2, S5, S6
         (* R_Remap.Value0x3 := 0.0 *)
          FSub S7, S7, S7
          Stp S6, S7, [ X2, Remap_Matrix.Value0x2 ]
         (* Second row *)
          LdP S0, S1, [ X0, Remap_Matrix.Value1x0 ]
          LdR S2, [ X0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          LdP S3, S4, [ X1, Remap_Matrix.Value0x0 ]
          LdP S5, S6, [ X1, Remap_Matrix.Value1x0 ]
          LdP S7, S8, [ X1, Remap_Matrix.Value2x0 ]
          FMul S9, S0, S3
          FMul S10, S0, S4
          FMAdd S9, S1, S5, S9
          FMAdd S10, S1, S6, S10
          FMAdd S9, S2, S7, S9
          FMAdd S10, S2, S8, S10
          StP S9, S10, [ X2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          LdR S3, [ X1, Remap_Matrix.Value0x2 ]
          LdR S4, [ X1, Remap_Matrix.Value1x2 ]
          LdR S5, [ X1, Remap_Matrix.Value2x2 ]
          FMul S6, S0, S3
          FMAdd S6, S1, S4, S6
          FMAdd S6, S2, S5, S6
         (* R_Remap.Value1x3 := 0.0 *)
          FSub S7, S7, S7
          StP S6, S7, [ X2, Remap_Matrix.Value1x2 ]
         (* Third row *)
          LdP S0, S1, [ X0, Remap_Matrix.Value2x0 ]
          LdR S2, [ X0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          LdP S3, S4, [ X1, Remap_Matrix.Value0x0 ]
          LdP S5, S6, [ X1, Remap_Matrix.Value1x0 ]
          LdP S7, S8, [ X1, Remap_Matrix.Value2x0 ]
          FMul S9, S0, S3
          FMul S10, S0, S4
          FMAdd S9, S1, S5, S9
          FMAdd S10, S1, S6, S10
          FMAdd S9, S2, S7, S9
          FMAdd S10, S2, S8, S10
          StP S9, S10, [ X2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          LdR S3, [ X1, Remap_Matrix.Value0x2 ]
          LdR S4, [ X1, Remap_Matrix.Value1x2 ]
          LdR S5, [ X1, Remap_Matrix.Value2x2 ]
          FMul S6, S0, S3
          FMAdd S6, S1, S4, S6
          FMAdd S6, S2, S5, S6
         (* R_Remap.Value2x3 := 0.0 *)
          FSub S7, S7, S7
          StP S6, S7, [ X2, Remap_Matrix.Value2x2 ]
         (* Forth row *)
          LdP S0, S1, [ X0, Remap_Matrix.Value3x0 ]
          LdR S2, [ X0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          LdP S3, S4, [ X1, Remap_Matrix.Value0x0 ]
          LdP S5, S6, [ X1, Remap_Matrix.Value1x0 ]
          LdP S7, S8, [ X1, Remap_Matrix.Value2x0 ]
          LdP S9, S10, [ X1, Remap_Matrix.Value3x0 ]
          FMAdd S9, S0, S3, S9
          FMAdd S10, S0, S4, S10
          FMAdd S9, S1, S5, S9
          FMAdd S10, S1, S6, S10
          FMAdd S9, S2, S7, S9
          FMAdd S10, S2, S8, S10
          StP S9, S10, [ X2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          LdR S3, [ X1, Remap_Matrix.Value0x2 ]
          LdR S4, [ X1, Remap_Matrix.Value1x2 ]
          LdR S5, [ X1, Remap_Matrix.Value2x2 ]
          LdR S6, [ X1, Remap_Matrix.Value3x2 ]
          FMAdd S6, S0, S3, S6
          FMAdd S6, S1, S4, S6
          FMAdd S6, S2, S5, S6
         (* R_Remap.Value3x3 := 0.0 *)
          FSub S7, S7, S7
          StP S6, S7, [ X2, Remap_Matrix.Value3x2 ]
        End [ 'X0', 'X1', 'X2', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7', 'S8', 'S9', 'S10' ];
       {$Else}
       { First row }
        R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                            A_Remap.Value0x1 * B_Remap.Value1x0 +
                            A_Remap.Value0x2 * B_Remap.Value2x0;
        R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                            A_Remap.Value0x1 * B_Remap.Value1x1 +
                            A_Remap.Value0x2 * B_Remap.Value2x1;
        R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                            A_Remap.Value0x1 * B_Remap.Value1x2 +
                            A_Remap.Value0x2 * B_Remap.Value2x2;
        R_Remap.Value0x3 := 0.0;
       { Second row }
        R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                            A_Remap.Value1x1 * B_Remap.Value1x0 +
                            A_Remap.Value1x2 * B_Remap.Value2x0;
        R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                            A_Remap.Value1x1 * B_Remap.Value1x1 +
                            A_Remap.Value1x2 * B_Remap.Value2x1;
        R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                            A_Remap.Value1x1 * B_Remap.Value1x2 +
                            A_Remap.Value1x2 * B_Remap.Value2x2;
        R_Remap.Value1x3 := 0.0;
       { Third row }
        R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                            A_Remap.Value2x1 * B_Remap.Value1x0 +
                            A_Remap.Value2x2 * B_Remap.Value2x0;
        R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                            A_Remap.Value2x1 * B_Remap.Value1x1 +
                            A_Remap.Value2x2 * B_Remap.Value2x1;
        R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                            A_Remap.Value2x1 * B_Remap.Value1x2 +
                            A_Remap.Value2x2 * B_Remap.Value2x2;
        R_Remap.Value2x3 := 0.0;
       { Forth row }
        R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                            A_Remap.Value3x1 * B_Remap.Value1x0 +
                            A_Remap.Value3x2 * B_Remap.Value2x0 +
                            B_Remap.Value3x0;
        R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                            A_Remap.Value3x1 * B_Remap.Value1x1 +
                            A_Remap.Value3x2 * B_Remap.Value2x1 +
                            B_Remap.Value3x1;
        R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                            A_Remap.Value3x1 * B_Remap.Value1x2 +
                            A_Remap.Value3x2 * B_Remap.Value2x2 +
                            B_Remap.Value3x2;
        R_Remap.Value3x3 := 0.0; {1.0}
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_Double( Var A, B, My_Result: Matrix_4x4 ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
       { First row, First element }
        FLd qword ptr [ ESi ]
        FLd qword ptr [ EDi ]
        FMulP
        Mov EAx, My_Result
        FLd qword ptr [ ESi + 8 ]
        FLd qword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 16 ]
        FLd qword ptr [ EDi + 64 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx ]
       { First row, second element }
        FLd qword ptr [ ESi ]
        FLd qword ptr [ EDi + 8 ]
        FMulP
        FLd qword ptr [ ESi + 8 ]
        FLd qword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 16 ]
        FLd qword ptr [ EDi + 72 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 8 ]
       { First row, Third element }
        FLd qword ptr [ ESi ]
        FLd qword ptr [ EDi + 16 ]
        FMulP
        FLd qword ptr [ ESi + 8 ]
        FLd qword ptr [ EDi + 48 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 16 ]
        FLd qword ptr [ EDi + 80 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 16 ]
       { First row, forth element }
        FldZ
        FStP qword ptr [ EAx + 24 ]
       { Second row, first element }
        FLd qword ptr [ ESi + 32 ]
        FLd qword ptr [ EDi ]
        FMulP
        FLd qword ptr [ ESi + 40 ]
        FLd qword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 48 ]
        FLd qword ptr [ EDi + 64 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 32 ]
       { Second row, Second element }
        FLd qword ptr [ ESi + 32 ]
        FLd qword ptr [ EDi + 8 ]
        FMulP
        FLd qword ptr [ ESi + 40 ]
        FLd qword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 48 ]
        FLd qword ptr [ EDi + 72 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 40 ]
       { Second row, Third element }
        FLd qword ptr [ ESi + 32 ]
        FLd qword ptr [ EDi + 16 ]
        FMulP
        FLd qword ptr [ ESi + 40 ]
        FLd qword ptr [ EDi + 48 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 48 ]
        FLd qword ptr [ EDi + 80 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 48 ]
       { Second row, Forth element }
        FldZ
        FStP qword ptr [ EAx + 56 ]
       { Third row, First element }
        FLd qword ptr [ ESi + 64 ]
        FLd qword ptr [ EDi ]
        FMulP
        FLd qword ptr [ ESi + 72 ]
        FLd qword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 80 ]
        FLd qword ptr [ EDi + 64 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 64 ]
       { Third row, Second element }
        FLd qword ptr [ ESi + 64 ]
        FLd qword ptr [ EDi + 8 ]
        FMulP
        FLd qword ptr [ ESi + 72 ]
        FLd qword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 80 ]
        FLd qword ptr [ EDi + 72 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 72 ]
       { Third row, Third element }
        FLd qword ptr [ ESi + 64 ]
        FLd qword ptr [ EDi + 16 ]
        FMulP
        FLd qword ptr [ ESi + 72 ]
        FLd qword ptr [ EDi + 48 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 80 ]
        FLd qword ptr [ EDi + 80 ]
        FMulP
        FAddP
        FStP qword ptr [ EAx + 80 ]
       { Third row, Forth element }
        FldZ
        FStP qword ptr [ EAx + 88 ]
       { Forth row, First element }
        FLd qword ptr [ ESi + 96 ]
        FLd qword ptr [ EDi ]
        FMulP
        FLd qword ptr [ ESi + 104 ]
        FLd qword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 112 ]
        FLd qword ptr [ EDi + 64 ]
        FMulP
        FAddP
        FLd qword ptr [ EDi + 96 ]
        FAddP
        FStP qword ptr [ EAx + 96 ]
       { Forth row, Second element }
        FLd qword ptr [ ESi + 96 ]
        FLd qword ptr [ EDi + 8 ]
        FMulP
        FLd qword ptr [ ESi + 104 ]
        FLd qword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 112 ]
        FLd qword ptr [ EDi + 72 ]
        FMulP
        FAddP
        FLd qword ptr [ EDi + 104 ]
        FAddP
        FStP qword ptr [ EAx + 104 ]
       { Forth row, Third element }
        FLd qword ptr [ ESi + 96 ]
        FLd qword ptr [ EDi + 16 ]
        FMulP
        FLd qword ptr [ ESi + 104 ]
        FLd qword ptr [ EDi + 48 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi + 112 ]
        FLd qword ptr [ EDi + 80 ]
        FMulP
        FAddP
        FLd qword ptr [ EDi + 112 ]
        FAddP
        FStP qword ptr [ EAx + 112 ]
       { Forth row, forth element }
        FLdZ
        FStP qword ptr [ EAx + 120 ]
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
       { First row, First element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x0
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value0x0
       { First row, second element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value0x1
       { First row, Third element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value0x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value0x2
       { First row, forth element }
        FldZ
        FStP qword ptr [ EAx ].Remap_Matrix.Value0x3
       { Second row, first element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value1x0
       { Second row, Second element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value1x1
       { Second row, Third element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value1x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value1x2
       { Second row, Forth element }
        FldZ
        FStP qword ptr [ EAx ].Remap_Matrix.Value1x3
       { Third row, First element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value2x0
       { Third row, Second element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value2x1
       { Third row, Third element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value2x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FStP qword ptr [ EAx ].Remap_Matrix.Value2x2
       { Third row, Forth element }
        FldZ
        FStP qword ptr [ EAx ].Remap_Matrix.Value2x3
       { Forth row, First element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FAdd qword ptr [ EDi ].Remap_Matrix.Value3x0
        FStP qword ptr [ EAx ].Remap_Matrix.Value3x0
       { Forth row, Second element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FAdd qword ptr [ EDi ].Remap_Matrix.Value3x1
        FStP qword ptr [ EAx ].Remap_Matrix.Value3x1
       { Forth row, Third element }
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x0
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x1
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ ESi ].Remap_Matrix.Value3x2
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FAdd qword ptr [ EDi ].Remap_Matrix.Value3x2
        FStP qword ptr [ EAx ].Remap_Matrix.Value3x2
       { Forth row, forth element }
        FLdZ
        FStP qword ptr [ EAx ].Remap_Matrix.Value3x3
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
       { First row, First element }
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x0
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value0x0
       { First row, second element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x1
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value0x1
       { First row, Third element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x2
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value0x2
       { First row, forth element }
        FldZ
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value0x3
       { Second row, first element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x0
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value1x0
       { Second row, Second element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x1
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value1x1
       { Second row, Third element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x2
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value1x2
       { Second row, Forth element }
        FldZ
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value1x3
       { Third row, First element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x0
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value2x0
       { Third row, Second element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x1
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value2x1
       { Third row, Third element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x2
        LEs Di, My_Result
        FAddP
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value2x2
       { Third row, Forth element }
        FldZ
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value2x3
       { Forth row, First element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x0
        FAddP
        FAdd qword ptr [ Es:Di ].Remap_Matrix.Value3x0
        LEs Di, My_Result
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value3x0
       { Forth row, Second element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x1
        FAddP
        FAdd qword ptr [ Es:Di ].Remap_Matrix.Value3x1
        LEs Di, My_Result
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value3x1
       { Forth row, Third element }
        LEs Di, B
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x2
        FAddP
        FAdd qword ptr [ Es:Di ].Remap_Matrix.Value3x2
        LEs Di, My_Result
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value3x2
       { Forth row, forth element }
        FLdZ
        FStP qword ptr [ Es:Di ].Remap_Matrix.Value3x3
        Pop Ds
        FWait
      End;
     {$Else}
      Var
        A_Remap: Remap_Matrix absolute A;
        B_Remap: Remap_Matrix absolute B;
        R_Remap: Remap_Matrix absolute My_Result;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_Double starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
         { First row, First element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x0
          Mov RAx, My_Result
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value0x0
         { First row, second element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value0x1
         { First row, Third element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value0x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value0x2
         { First row, forth element }
          FldZ
          FStP qword ptr [ RAx ].Remap_Matrix.Value0x3
         { Second row, first element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x0
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value1x0
         { Second row, Second element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value1x1
         { Second row, Third element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value1x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value1x2
         { Second row, Forth element }
          FldZ
          FStP qword ptr [ RAx ].Remap_Matrix.Value1x3
         { Third row, First element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x0
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value2x0
         { Third row, Second element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value2x1
         { Third row, Third element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value2x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FStP qword ptr [ RAx ].Remap_Matrix.Value2x2
         { Third row, Forth element }
          FldZ
          FStP qword ptr [ RAx ].Remap_Matrix.Value2x3
         { Forth row, First element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x0
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x0
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x0
          FAddP
          FAdd qword ptr [ RBx ].Remap_Matrix.Value3x0
          FStP qword ptr [ RAx ].Remap_Matrix.Value3x0
         { Forth row, Second element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x1
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x1
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x1
          FAddP
          FAdd qword ptr [ RBx ].Remap_Matrix.Value3x1
          FStP qword ptr [ RAx ].Remap_Matrix.Value3x1
         { Forth row, Third element }
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x0
          FMul qword ptr [ RBx ].Remap_Matrix.Value0x2
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x1
          FMul qword ptr [ RBx ].Remap_Matrix.Value1x2
          FAddP
          FLd qword ptr [ RSi ].Remap_Matrix.Value3x2
          FMul qword ptr [ RBx ].Remap_Matrix.Value2x2
          FAddP
          FAdd qword ptr [ RBx ].Remap_Matrix.Value3x2
          FStP qword ptr [ RAx ].Remap_Matrix.Value3x2
         { Forth row, forth element }
          FLdZ
          FStP qword ptr [ RAx ].Remap_Matrix.Value3x3
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
         (* First row *)
          LdFD F0, [ R0, Remap_Matrix.Value0x0 ]
          LdFD F1, [ R0, Remap_Matrix.Value0x1 ]
          LdFD F2, [ R0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value0x1 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x3 := 0.0 *)
          SuFD F6, F6, F6
          StFD F6, [ R2, Remap_Matrix.Value0x3 ]
         (* Second row *)
          LdFD F0, [ R0, Remap_Matrix.Value1x0 ]
          LdFD F1, [ R0, Remap_Matrix.Value1x1 ]
          LdFD F2, [ R0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value1x1 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x3 := 0.0 *)
          SuFD F6, F6, F6
          StFD F6, [ R2, Remap_Matrix.Value1x3 ]
         (* Third row *)
          LdFD F0, [ R0, Remap_Matrix.Value2x0 ]
          LdFD F1, [ R0, Remap_Matrix.Value2x1 ]
          LdFD F2, [ R0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value2x1 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x3 := 0.0 *)
          SuFD F6, F6, F6
          StFD F6, [ R2, Remap_Matrix.Value2x3 ]
         (* Forth row *)
          LdFD F0, [ R0, Remap_Matrix.Value3x0 ]
          LdFD F1, [ R0, Remap_Matrix.Value3x1 ]
          LdFD F2, [ R0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x0 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          LdFD F7, [ R1, Remap_Matrix.Value3x0 ]
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x1 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          LdFD F7, [ R1, Remap_Matrix.Value3x1 ]
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value3x1 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          LdFD F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x2 ]
          MuFD F6, F0, F3
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          LdFD F7, [ R1, Remap_Matrix.Value3x2 ]
          AdFD F6, F6, F7
          StFD F6, [ R2, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x3 := 0.0 *)
          SuFD F7, F7, F7
          StFD F7, [ R2, Remap_Matrix.Value3x3 ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
         (* First row *)
          FLdD D12, [ R0, Remap_Matrix.Value0x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value0x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x0 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x1 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value0x1 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x2 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value0x3 ]
         (* Second row *)
          FLdD D12, [ R0, Remap_Matrix.Value1x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value1x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x0 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x1 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value1x1 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x2 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value1x3 ]
         (* Third row *)
          FLdD D12, [ R0, Remap_Matrix.Value2x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value2x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x0 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x1 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value2x1 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x2 ]
          FMulD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value2x3 ]
         (* Forth row *)
          FLdD D12, [ R0, Remap_Matrix.Value3x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value3x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x0 ]
          FLdD D0, [ R1, Remap_Matrix.Value3x0 ]
          FMAcD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x1 ]
          FLdD D0, [ R1, Remap_Matrix.Value3x1 ]
          FMAcD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value3x1 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          FLdD D4, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D5, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D6, [ R1, Remap_Matrix.Value2x2 ]
          FLdD D0, [ R1, Remap_Matrix.Value3x2 ]
          FMAcD D0, D12, D4
          FMAcD D0, D13, D5
          FMAcD D0, D14, D6
          FStD D0, [ R2, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value3x3 ]
        End [ 'R0', 'R1', 'R2', 'D0', 'D4', 'D5', 'D6', 'D12', 'D13', 'D14'  ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X2, My_Result
         (* First row *)
          LdP D0, D1, [ X0, Remap_Matrix.Value0x0 ]
          LdR D2, [ X0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          LdP D3, D4, [ X1, Remap_Matrix.Value0x0 ]
          LdP D5, D6, [ X1, Remap_Matrix.Value1x0 ]
          LdP D7, D8, [ X1, Remap_Matrix.Value2x0 ]
          FMul D9, D0, D3
          FMul D10, D0, D4
          FMAdd D9, D1, D5, D9
          FMAdd D10, D1, D6, D10
          FMAdd D9, D2, D7, D9
          FMAdd D10, D2, D8, D10
          StP D9, D10, [ X2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          LdR D3, [ X1, Remap_Matrix.Value0x2 ]
          LdR D4, [ X1, Remap_Matrix.Value1x2 ]
          LdR D5, [ X1, Remap_Matrix.Value2x2 ]
          FMul D6, D0, D3
          FMAdd D6, D1, D4, D6
          FMAdd D6, D2, D5, D6
         (* R_Remap.Value0x3 := 0.0 *)
          FSub D7, D7, D7
          Stp D6, D7, [ X2, Remap_Matrix.Value0x2 ]
         (* Second row *)
          LdP D0, D1, [ X0, Remap_Matrix.Value1x0 ]
          LdR D2, [ X0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          LdP D3, D4, [ X1, Remap_Matrix.Value0x0 ]
          LdP D5, D6, [ X1, Remap_Matrix.Value1x0 ]
          LdP D7, D8, [ X1, Remap_Matrix.Value2x0 ]
          FMul D9, D0, D3
          FMul D10, D0, D4
          FMAdd D9, D1, D5, D9
          FMAdd D10, D1, D6, D10
          FMAdd D9, D2, D7, D9
          FMAdd D10, D2, D8, D10
          StP D9, D10, [ X2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          LdR D3, [ X1, Remap_Matrix.Value0x2 ]
          LdR D4, [ X1, Remap_Matrix.Value1x2 ]
          LdR D5, [ X1, Remap_Matrix.Value2x2 ]
          FMul D6, D0, D3
          FMAdd D6, D1, D4, D6
          FMAdd D6, D2, D5, D6
         (* R_Remap.Value1x3 := 0.0 *)
          FSub D7, D7, D7
          StP D6, D7, [ X2, Remap_Matrix.Value1x2 ]
         (* Third row *)
          LdP D0, D1, [ X0, Remap_Matrix.Value2x0 ]
          LdR D2, [ X0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          LdP D3, D4, [ X1, Remap_Matrix.Value0x0 ]
          LdP D5, D6, [ X1, Remap_Matrix.Value1x0 ]
          LdP D7, D8, [ X1, Remap_Matrix.Value2x0 ]
          FMul D9, D0, D3
          FMul D10, D0, D4
          FMAdd D9, D1, D5, D9
          FMAdd D10, D1, D6, D10
          FMAdd D9, D2, D7, D9
          FMAdd D10, D2, D8, D10
          StP D9, D10, [ X2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          LdR D3, [ X1, Remap_Matrix.Value0x2 ]
          LdR D4, [ X1, Remap_Matrix.Value1x2 ]
          LdR D5, [ X1, Remap_Matrix.Value2x2 ]
          FMul D6, D0, D3
          FMAdd D6, D1, D4, D6
          FMAdd D6, D2, D5, D6
         (* R_Remap.Value2x3 := 0.0 *)
          FSub D7, D7, D7
          StP D6, D7, [ X2, Remap_Matrix.Value2x2 ]
         (* Forth row *)
          LdP D0, D1, [ X0, Remap_Matrix.Value3x0 ]
          LdR D2, [ X0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          LdP D3, D4, [ X1, Remap_Matrix.Value0x0 ]
          LdP D5, D6, [ X1, Remap_Matrix.Value1x0 ]
          LdP D7, D8, [ X1, Remap_Matrix.Value2x0 ]
          LdP D9, D10, [ X1, Remap_Matrix.Value3x0 ]
          FMAdd D9, D0, D3, D9
          FMAdd D10, D0, D4, D10
          FMAdd D9, D1, D5, D9
          FMAdd D10, D1, D6, D10
          FMAdd D9, D2, D7, D9
          FMAdd D10, D2, D8, D10
          StP D9, D10, [ X2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          LdR D3, [ X1, Remap_Matrix.Value0x2 ]
          LdR D4, [ X1, Remap_Matrix.Value1x2 ]
          LdR D5, [ X1, Remap_Matrix.Value2x2 ]
          LdR D6, [ X1, Remap_Matrix.Value3x2 ]
          FMAdd D6, D0, D3, D6
          FMAdd D6, D1, D4, D6
          FMAdd D6, D2, D5, D6
         (* R_Remap.Value3x3 := 0.0 *)
          FSub D7, D7, D7
          StP D6, D7, [ X2, Remap_Matrix.Value3x2 ]
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10' ];
       {$Else}
       { First row }
        R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                            A_Remap.Value0x1 * B_Remap.Value1x0 +
                            A_Remap.Value0x2 * B_Remap.Value2x0;
        R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                            A_Remap.Value0x1 * B_Remap.Value1x1 +
                            A_Remap.Value0x2 * B_Remap.Value2x1;
        R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                            A_Remap.Value0x1 * B_Remap.Value1x2 +
                            A_Remap.Value0x2 * B_Remap.Value2x2;
        R_Remap.Value0x3 := 0.0;
       { Second row }
        R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                            A_Remap.Value1x1 * B_Remap.Value1x0 +
                            A_Remap.Value1x2 * B_Remap.Value2x0;
        R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                            A_Remap.Value1x1 * B_Remap.Value1x1 +
                            A_Remap.Value1x2 * B_Remap.Value2x1;
        R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                            A_Remap.Value1x1 * B_Remap.Value1x2 +
                            A_Remap.Value1x2 * B_Remap.Value2x2;
        R_Remap.Value1x3 := 0.0;
       { Third row }
        R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                            A_Remap.Value2x1 * B_Remap.Value1x0 +
                            A_Remap.Value2x2 * B_Remap.Value2x0;
        R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                            A_Remap.Value2x1 * B_Remap.Value1x1 +
                            A_Remap.Value2x2 * B_Remap.Value2x1;
        R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                            A_Remap.Value2x1 * B_Remap.Value1x2 +
                            A_Remap.Value2x2 * B_Remap.Value2x2;
        R_Remap.Value2x3 := 0.0;
       { Forth row }
        R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                            A_Remap.Value3x1 * B_Remap.Value1x0 +
                            A_Remap.Value3x2 * B_Remap.Value2x0 +
                            B_Remap.Value3x0;
        R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                            A_Remap.Value3x1 * B_Remap.Value1x1 +
                            A_Remap.Value3x2 * B_Remap.Value2x1 +
                            B_Remap.Value3x1;
        R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                            A_Remap.Value3x1 * B_Remap.Value1x2 +
                            A_Remap.Value3x2 * B_Remap.Value2x2 +
                            B_Remap.Value3x2;
        R_Remap.Value3x3 := 0.0; {1.0}
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_Double finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_Extended( Var A, B, My_Result: Matrix_4x4 ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, A
        Mov EDi, B
       { First row, First element }
        FLd tbyte ptr [ ESi ]
        FLd tbyte ptr [ EDi ]
        FMulP
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi + 10 ]
        FLd tbyte ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 20 ]
        FLd tbyte ptr [ EDi + 80 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ]
       { First row, second element }
        FLd tbyte ptr [ ESi ]
        FLd tbyte ptr [ EDi + 10 ]
        FMulP
        FLd tbyte ptr [ ESi + 10 ]
        FLd tbyte ptr [ EDi + 50 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 20 ]
        FLd tbyte ptr [ EDi + 90 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 10 ]
       { First row, Third element }
        FLd tbyte ptr [ ESi ]
        FLd tbyte ptr [ EDi + 20 ]
        FMulP
        FLd tbyte ptr [ ESi + 10 ]
        FLd tbyte ptr [ EDi + 60 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 20 ]
        FLd tbyte ptr [ EDi + 100 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 20 ]
       { First row, forth element }
        FldZ
        FStP tbyte ptr [ EAx + 30 ]
       { Second row, first element }
        FLd tbyte ptr [ ESi + 40 ]
        FLd tbyte ptr [ EDi ]
        FMulP
        FLd tbyte ptr [ ESi + 50 ]
        FLd tbyte ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 60 ]
        FLd tbyte ptr [ EDi + 80 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 40 ]
       { Second row, Second element }
        FLd tbyte ptr [ ESi + 40 ]
        FLd tbyte ptr [ EDi + 10 ]
        FMulP
        FLd tbyte ptr [ ESi + 50 ]
        FLd tbyte ptr [ EDi + 50 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 60 ]
        FLd tbyte ptr [ EDi + 90 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 50 ]
       { Second row, Third element }
        FLd tbyte ptr [ ESi + 40 ]
        FLd tbyte ptr [ EDi + 20 ]
        FMulP
        FLd tbyte ptr [ ESi + 50 ]
        FLd tbyte ptr [ EDi + 60 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 60 ]
        FLd tbyte ptr [ EDi + 100 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 60 ]
       { Second row, Forth element }
        FldZ
        FStP tbyte ptr [ EAx + 70 ]
       { Third row, First element }
        FLd tbyte ptr [ ESi + 80 ]
        FLd tbyte ptr [ EDi ]
        FMulP
        FLd tbyte ptr [ ESi + 90 ]
        FLd tbyte ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 100 ]
        FLd tbyte ptr [ EDi + 80 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 80 ]
       { Third row, Second element }
        FLd tbyte ptr [ ESi + 80 ]
        FLd tbyte ptr [ EDi + 10 ]
        FMulP
        FLd tbyte ptr [ ESi + 90 ]
        FLd tbyte ptr [ EDi + 50 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 100 ]
        FLd tbyte ptr [ EDi + 90 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 90 ]
       { Third row, Third element }
        FLd tbyte ptr [ ESi + 80 ]
        FLd tbyte ptr [ EDi + 20 ]
        FMulP
        FLd tbyte ptr [ ESi + 90 ]
        FLd tbyte ptr [ EDi + 60 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 100 ]
        FLd tbyte ptr [ EDi + 100 ]
        FMulP
        FAddP
        FStP tbyte ptr [ EAx + 100 ]
       { Third row, Forth element }
        FldZ
        FStP tbyte ptr [ EAx + 110 ]
       { Forth row, First element }
        FLd tbyte ptr [ ESi + 120 ]
        FLd tbyte ptr [ EDi ]
        FMulP
        FLd tbyte ptr [ ESi + 130 ]
        FLd tbyte ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 140 ]
        FLd tbyte ptr [ EDi + 80 ]
        FMulP
        FAddP
        FLd tbyte ptr [ EDi + 120 ]
        FAddP
        FStP tbyte ptr [ EAx + 120 ]
       { Forth row, Second element }
        FLd tbyte ptr [ ESi + 120 ]
        FLd tbyte ptr [ EDi + 10 ]
        FMulP
        FLd tbyte ptr [ ESi + 130 ]
        FLd tbyte ptr [ EDi + 50 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 140 ]
        FLd tbyte ptr [ EDi + 90 ]
        FMulP
        FAddP
        FLd tbyte ptr [ EDi + 130 ]
        FAddP
        FStP tbyte ptr [ EAx + 130 ]
       { Forth row, Third element }
        FLd tbyte ptr [ ESi + 120 ]
        FLd tbyte ptr [ EDi + 20 ]
        FMulP
        FLd tbyte ptr [ ESi + 130 ]
        FLd tbyte ptr [ EDi + 60 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi + 140 ]
        FLd tbyte ptr [ EDi + 100 ]
        FMulP
        FAddP
        FLd tbyte ptr [ EDi + 140 ]
        FAddP
        FStP tbyte ptr [ EAx + 140 ]
       { Forth row, forth element }
        FLd1
        FStP tbyte ptr [ EAx + 150 ]
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, A
        Mov EDi, B
       { First row, First element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x0
        FMulP
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x0
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value0x0
       { First row, second element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x1
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value0x1
       { First row, Third element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value0x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x2
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value0x2
       { First row, forth element }
        FldZ
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value0x3
       { Second row, first element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x0
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value1x0
       { Second row, Second element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x1
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value1x1
       { Second row, Third element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value1x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x2
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value1x2
       { Second row, Forth element }
        FldZ
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value1x3
       { Third row, First element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x0
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value2x0
       { Third row, Second element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x1
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value2x1
       { Third row, Third element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value2x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x2
        FMulP
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value2x2
       { Third row, Forth element }
        FldZ
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value2x3
       { Forth row, First element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x0
        FMulP
        FAddP
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value3x0
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value3x0
       { Forth row, Second element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x1
        FMulP
        FAddP
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value3x1
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value3x1
       { Forth row, Third element }
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x0
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x1
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Remap_Matrix.Value3x2
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x2
        FMulP
        FAddP
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value3x2
        FAddP
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value3x2
       { Forth row, forth element }
        FLdZ
        FStP tbyte ptr [ EAx ].Remap_Matrix.Value3x3
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, A
        LEs Di, B
       { First row, First element }
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x0
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value0x0
       { First row, second element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x1
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value0x1
       { First row, Third element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value0x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x2
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value0x2
       { First row, forth element }
        FldZ
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value0x3
       { Second row, first element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x0
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value1x0
       { Second row, Second element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x1
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value1x1
       { Second row, Third element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value1x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x2
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value1x2
       { Second row, Forth element }
        FldZ
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value1x3
       { Third row, First element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x0
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value2x0
       { Third row, Second element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x1
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value2x1
       { Third row, Third element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value2x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x2
        FMulP
        LEs Di, My_Result
        FAddP
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value2x2
       { Third row, Forth element }
        FldZ
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value2x3
       { Forth row, First element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x0
        FMulP
        FAddP
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value3x0
        FAddP
        LEs Di, My_Result
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value3x0
       { Forth row, Second element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x1
        FMulP
        FAddP
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value3x1
        FAddP
        LEs Di, My_Result
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value3x1
       { Forth row, Third element }
        LEs Di, B
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x0
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x1
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Remap_Matrix.Value3x2
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x2
        FMulP
        FAddP
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value3x2
        FAddP
        LEs Di, My_Result
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value3x2
       { Forth row, forth element }
        FLdZ
        FStP tbyte ptr [ Es:Di ].Remap_Matrix.Value3x3
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, A
          Mov RBx, B
         { First row, First element }
          FLd [ RSi ].Remap_Matrix.Value0x0
          FLd [ RBx ].Remap_Matrix.Value0x0
          FMulP
          Mov RAx, My_Result
          FLd [ RSi ].Remap_Matrix.Value0x1
          FLd [ RBx ].Remap_Matrix.Value1x0
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value0x2
          FLd [ RBx ].Remap_Matrix.Value2x0
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value0x0
         { First row, second element }
          FLd [ RSi ].Remap_Matrix.Value0x0
          FLd [ RBx ].Remap_Matrix.Value0x1
          FMulP
          FLd [ RSi ].Remap_Matrix.Value0x1
          FLd [ RBx ].Remap_Matrix.Value1x1
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value0x2
          FLd [ RBx ].Remap_Matrix.Value2x1
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value0x1
         { First row, Third element }
          FLd [ RSi ].Remap_Matrix.Value0x0
          FLd [ RBx ].Remap_Matrix.Value0x2
          FMulP
          FLd [ RSi ].Remap_Matrix.Value0x1
          FLd [ RBx ].Remap_Matrix.Value1x2
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value0x2
          FLd [ RBx ].Remap_Matrix.Value2x2
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value0x2
         { First row, forth element }
          FldZ
          FStP [ RAx ].Remap_Matrix.Value0x3
         { Second row, first element }
          FLd [ RSi ].Remap_Matrix.Value1x0
          FLd [ RBx ].Remap_Matrix.Value0x0
          FMulP
          FLd [ RSi ].Remap_Matrix.Value1x1
          FLd [ RBx ].Remap_Matrix.Value1x0
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value1x2
          FLd [ RBx ].Remap_Matrix.Value2x0
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value1x0
         { Second row, Second element }
          FLd [ RSi ].Remap_Matrix.Value1x0
          FLd [ RBx ].Remap_Matrix.Value0x1
          FMulP
          FLd [ RSi ].Remap_Matrix.Value1x1
          FLd [ RBx ].Remap_Matrix.Value1x1
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value1x2
          FLd [ RBx ].Remap_Matrix.Value2x1
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value1x1
         { Second row, Third element }
          FLd [ RSi ].Remap_Matrix.Value1x0
          FLd [ RBx ].Remap_Matrix.Value0x2
          FMulP
          FLd [ RSi ].Remap_Matrix.Value1x1
          FLd [ RBx ].Remap_Matrix.Value1x2
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value1x2
          FLd [ RBx ].Remap_Matrix.Value2x2
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value1x2
         { Second row, Forth element }
          FldZ
          FStP [ RAx ].Remap_Matrix.Value1x3
         { Third row, First element }
          FLd [ RSi ].Remap_Matrix.Value2x0
          FLd [ RBx ].Remap_Matrix.Value0x0
          FMulP
          FLd [ RSi ].Remap_Matrix.Value2x1
          FLd [ RBx ].Remap_Matrix.Value1x0
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value2x2
          FLd [ RBx ].Remap_Matrix.Value2x0
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value2x0
         { Third row, Second element }
          FLd [ RSi ].Remap_Matrix.Value2x0
          FLd [ RBx ].Remap_Matrix.Value0x1
          FMulP
          FLd [ RSi ].Remap_Matrix.Value2x1
          FLd [ RBx ].Remap_Matrix.Value1x1
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value2x2
          FLd [ RBx ].Remap_Matrix.Value2x1
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value2x1
         { Third row, Third element }
          FLd [ RSi ].Remap_Matrix.Value2x0
          FLd [ RBx ].Remap_Matrix.Value0x2
          FMulP
          FLd [ RSi ].Remap_Matrix.Value2x1
          FLd [ RBx ].Remap_Matrix.Value1x2
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value2x2
          FLd [ RBx ].Remap_Matrix.Value2x2
          FMulP
          FAddP
          FStP [ RAx ].Remap_Matrix.Value2x2
         { Third row, Forth element }
          FldZ
          FStP [ RAx ].Remap_Matrix.Value2x3
         { Forth row, First element }
          FLd [ RSi ].Remap_Matrix.Value3x0
          FLd [ RBx ].Remap_Matrix.Value0x0
          FMulP
          FLd [ RSi ].Remap_Matrix.Value3x1
          FLd [ RBx ].Remap_Matrix.Value1x0
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value3x2
          FLd [ RBx ].Remap_Matrix.Value2x0
          FMulP
          FAddP
          FLd [ RBx ].Remap_Matrix.Value3x0
          FAddP
          FStP [ RAx ].Remap_Matrix.Value3x0
         { Forth row, Second element }
          FLd [ RSi ].Remap_Matrix.Value3x0
          FLd [ RBx ].Remap_Matrix.Value0x1
          FMulP
          FLd [ RSi ].Remap_Matrix.Value3x1
          FLd [ RBx ].Remap_Matrix.Value1x1
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value3x2
          FLd [ RBx ].Remap_Matrix.Value2x1
          FMulP
          FAddP
          FLd [ RBx ].Remap_Matrix.Value3x1
          FAddP
          FStP [ RAx ].Remap_Matrix.Value3x1
         { Forth row, Third element }
          FLd [ RSi ].Remap_Matrix.Value3x0
          FLd [ RBx ].Remap_Matrix.Value0x2
          FMulP
          FLd [ RSi ].Remap_Matrix.Value3x1
          FLd [ RBx ].Remap_Matrix.Value1x2
          FMulP
          FAddP
          FLd [ RSi ].Remap_Matrix.Value3x2
          FLd [ RBx ].Remap_Matrix.Value2x2
          FMulP
          FAddP
          FLd [ RBx ].Remap_Matrix.Value3x2
          FAddP
          FStP [ RAx ].Remap_Matrix.Value3x2
         { Forth row, forth element }
          FLdZ
          FStP [ RAx ].Remap_Matrix.Value3x3
          FWait
        End [ 'RAx', 'RBx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       { First row }
        My_Result[ 0, 0 ] := A[ 0, 0 ] * B[ 0, 0 ] + A[ 0, 1 ] * B[ 1, 0 ] + A[ 0, 2 ] * B[ 2, 0 ];
        My_Result[ 0, 1 ] := A[ 0, 0 ] * B[ 0, 1 ] + A[ 0, 1 ] * B[ 1, 1 ] + A[ 0, 2 ] * B[ 2, 1 ];
        My_Result[ 0, 2 ] := A[ 0, 0 ] * B[ 0, 2 ] + A[ 0, 1 ] * B[ 1, 2 ] + A[ 0, 2 ] * B[ 2, 2 ];
        My_Result[ 0, 3 ] := 0.0;
       { Second row }
        My_Result[ 1, 0 ] := A[ 1, 0 ] * B[ 0, 0 ] + A[ 1, 1 ] * B[ 1, 0 ] + A[ 1, 2 ] * B[ 2, 0 ];
        My_Result[ 1, 1 ] := A[ 1, 0 ] * B[ 0, 1 ] + A[ 1, 1 ] * B[ 1, 1 ] + A[ 1, 2 ] * B[ 2, 1 ];
        My_Result[ 1, 2 ] := A[ 1, 0 ] * B[ 0, 2 ] + A[ 1, 1 ] * B[ 1, 2 ] + A[ 1, 2 ] * B[ 2, 2 ];
        My_Result[ 1, 3 ] := 0.0;
       { Third row }
        My_Result[ 2, 0 ] := A[ 2, 0 ] * B[ 0, 0 ] + A[ 2, 1 ] * B[ 1, 0 ] + A[ 2, 2 ] * B[ 2, 0 ];
        My_Result[ 2, 1 ] := A[ 2, 0 ] * B[ 0, 1 ] + A[ 2, 1 ] * B[ 1, 1 ] + A[ 2, 2 ] * B[ 2, 1 ];
        My_Result[ 2, 2 ] := A[ 2, 0 ] * B[ 0, 2 ] + A[ 2, 1 ] * B[ 1, 2 ] + A[ 2, 2 ] * B[ 2, 2 ];
        My_Result[ 2, 3 ] := 0.0;
       { Forth row }
        My_Result[ 3, 0 ] := A[ 3, 0 ] * B[ 0, 0 ] + A[ 3, 1 ] * B[ 1, 0 ] + A[ 3, 2 ] * B[ 2, 0 ] + B[ 3, 0 ];
        My_Result[ 3, 1 ] := A[ 3, 0 ] * B[ 0, 1 ] + A[ 3, 1 ] * B[ 1, 1 ] + A[ 3, 2 ] * B[ 2, 1 ] + B[ 3, 1 ];
        My_Result[ 3, 2 ] := A[ 3, 0 ] * B[ 0, 2 ] + A[ 3, 1 ] * B[ 1, 2 ] + A[ 3, 2 ] * B[ 2, 2 ] + B[ 3, 2 ];
        My_Result[ 3, 3 ] := 0.0; {1.0}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_3DNow_Single( Var A, B, My_Result: Matrix_4x4 ); Far;
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        ClD
        Mov ESi, A
        Mov EDi, My_Result
        Mov EAx, 4
        !Repeat1:
        Db $0F, $6E, $26       { MovD MM4,[ESi] }
        Mov EBx, B
        Add ESi, 4
        Db $0F, $6F, $03       { MovQ MM0,[EBx] }
        Db $0F, $62, $E4       { PUnPckHDQ MM4,MM4 }
        Db $0F, $6F, $4B, 8    { MovQ MM1,[EBx+8] }
        Db $0F, $0F, $C4, $B4  { PFMul MM0,MM4 }
        Add EBx, 16
        Db $0F, $0F, $CC, $B4  { PFMul MM1,MM4 }
        Mov ECx, 3
        !Repeat2:
        Db $0F, $6E, $26       { MovD MM4,[ESi] }
        Db $0F, $6F, $13       { MovQ MM2,[EBx] }
        Add ESi, 4
        Db $0F, $62, $E4       { PUnPckHDQ MM4,MM4 }
        Db $0F, $6F, $5B, 8    { MovQ MM3,[EBx+8] }
        Db $0F, $0F, $D4, $B4  { PFMul MM2,MM4 }
        Add EBx, 16
        Db $0F, $0F, $DC, $B4  { PFMul MM3,MM4 }
        Db $0F, $0F, $C2, $9E  { PFAdd MM0,MM2 }
        Db $0F, $0F, $CB, $9E  { PFAdd MM1,MM3 }
        Loop !Repeat2
        Db $0F, $7F, $07       { MovQ [EDi],MM0 }
        Db $0F, $7F, $4F, 8    { MovQ [EDi+8],MM1 }
        Add EDi, 16
        Dec EAx
        JG !Repeat1
        Dw $0E0F
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push EAx
          Push EBx
          Push ECx
          Push ESi
          Push EDi
          ClD
          Mov ESi, A
          Mov EDi, My_Result
          Mov EAx, 4
          @Repeat1:
          Db $0F, $6E, $26       { MovD MM4,[ESi] }
          Mov EBx, B
          Add ESi, 4
          Db $0F, $6F, $03       { MovQ MM0,[EBx] }
          Db $0F, $62, $E4       { PUnPckHDQ MM4,MM4 }
          Db $0F, $6F, $4B, 8    { MovQ MM1,[EBx+8] }
          Db $0F, $0F, $C4, $B4  { PFMul MM0,MM4 }
          Add EBx, 16
          Db $0F, $0F, $CC, $B4  { PFMul MM1,MM4 }
          Mov ECx, 3
          @Repeat2:
          Db $0F, $6E, $26       { MovD MM4,[ESi] }
          Db $0F, $6F, $13       { MovQ MM2,[EBx] }
          Add ESi, 4
          Db $0F, $62, $E4       { PUnPckHDQ MM4,MM4 }
          Db $0F, $6F, $5B, 8    { MovQ MM3,[EBx+8] }
          Db $0F, $0F, $D4, $B4  { PFMul MM2,MM4 }
          Add EBx, 16
          Db $0F, $0F, $DC, $B4  { PFMul MM3,MM4 }
          Db $0F, $0F, $C2, $9E  { PFAdd MM0,MM2 }
          Db $0F, $0F, $CB, $9E  { PFAdd MM1,MM3 }
          Loop @Repeat2
          Db $0F, $7F, $07       { MovQ [EDi],MM0 }
          Db $0F, $7F, $4F, 8    { MovQ [EDi+8],MM1 }
          Add EDi, 16
          Dec EAx
          JG @Repeat1
          Dw FEMMS
          Pop EDi
          Pop ESi
          Pop ECx
          Pop EBx
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_3DNow_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          ClD
          Mov RSi, A
          Mov RDx, My_Result
          Mov RAx, 4
          @Repeat1:
          MovD MM4, [ RSi ]
          Mov EBx, B
          Add RSi, 4
          MovQ MM0, [ RBx ]
          PUNPCKHDQ MM4, MM4
          MovQ MM1, [ RBx + 8 ]
          PFMul MM0, MM4
          Add RBx, 16
          PFMul MM1, MM4
          Mov RCx, 3
          @Repeat2:
          MovD MM4, [ RSi ]
          MovQ MM2, [ RBx ]
          Add RSi, 4
          PUNPCKHDQ MM4, MM4
          MovQ MM3, [ RBx + 8 ]
          PFMul MM2, MM4
          Add RBx, 16
          PFMul MM3, MM4
          PFAdd MM0, MM2
          PFAdd MM1, MM3
          Loop @Repeat2
          MovQ [ RDx ], MM0
          MovQ [ RDx + 8 ], MM1
          Add RDx, 16
          Dec RAx
          JG @Repeat1
          FEMMS
        End [ 'RAx', 'RBx', 'RCx', 'RDx', 'RSi', 'MM0', 'MM1', 'MM2', 'MM3', 'MM4' ];
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Matrix_Multiply_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}

   (* The SSE single precision version of Matrix Multiply *)  {SSE=2}
    Procedure Matrix_Multiply_SSE_Single( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{Revised}
       {$IfDef AMD64}
        Asm
         { All 4 Rows at same time, saves lots of time & no loops too }
          Mov RAx, A
          Mov R8, B
          Mov R9, My_Result
         { First Row }
          MovUPS Xmm4, [ R8 ].Remap_Matrix.Value0x0
          MovUPS Xmm5, [ R8 ].Remap_Matrix.Value1x0
          MovUPS Xmm6, [ R8 ].Remap_Matrix.Value2x0
          MovUPS Xmm7, [ R8 ].Remap_Matrix.Value3x0
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ RAx ].Remap_Matrix.Value0x0
          MovSS Xmm1, [ RAx ].Remap_Matrix.Value0x1
          MovSS Xmm2, [ RAx ].Remap_Matrix.Value0x2
          MovSS Xmm3, [ RAx ].Remap_Matrix.Value0x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ R9 ].Remap_Matrix.Value0x0, Xmm0
         { Second row }
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ RAx ].Remap_Matrix.Value1x0
          MovSS Xmm1, [ RAx ].Remap_Matrix.Value1x1
          MovSS Xmm2, [ RAx ].Remap_Matrix.Value1x2
          MovSS Xmm3, [ RAx ].Remap_Matrix.Value1x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ R9 ].Remap_Matrix.Value1x0, Xmm0
         { Third Row }
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ RAx ].Remap_Matrix.Value2x0
          MovSS Xmm1, [ RAx ].Remap_Matrix.Value2x1
          MovSS Xmm2, [ RAx ].Remap_Matrix.Value2x2
          MovSS Xmm3, [ RAx ].Remap_Matrix.Value2x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ R9 ].Remap_Matrix.Value2x0, Xmm0
         { Forth Row }
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ RAx ].Remap_Matrix.Value3x0
          MovSS Xmm1, [ RAx ].Remap_Matrix.Value3x1
          MovSS Xmm2, [ RAx ].Remap_Matrix.Value3x2
          MovSS Xmm3, [ RAx ].Remap_Matrix.Value3x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ R9 ].Remap_Matrix.Value3x0, Xmm0
        End [ 'RAx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push EBx
          Push EDi
         { All 4 Rows at same time, saves lots of time & no loops too }
          Mov EAx, A
          Mov EBx, B
          Mov EDi, My_Result
         {$IfDef KnowSSE}
          MovUPS Xmm4, [ EBx ].Remap_Matrix.Value0x0
          MovUPS Xmm5, [ EBx ].Remap_Matrix.Value1x0
          MovUPS Xmm6, [ EBx ].Remap_Matrix.Value2x0
          MovUPS Xmm7, [ EBx ].Remap_Matrix.Value3x0
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ EAx ].Remap_Matrix.Value0x0
          MovSS Xmm1, [ EAx ].Remap_Matrix.Value0x1
          MovSS Xmm2, [ EAx ].Remap_Matrix.Value0x2
          MovSS Xmm3, [ EAx ].Remap_Matrix.Value0x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ EDi ].Remap_Matrix.Value0x0, Xmm0
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ EAx ].Remap_Matrix.Value1x0
          MovSS Xmm1, [ EAx ].Remap_Matrix.Value1x1
          MovSS Xmm2, [ EAx ].Remap_Matrix.Value1x2
          MovSS Xmm3, [ EAx ].Remap_Matrix.Value1x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ EDi ].Remap_Matrix.Value1x0, Xmm0
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ EAx ].Remap_Matrix.Value2x0
          MovSS Xmm1, [ EAx ].Remap_Matrix.Value2x1
          MovSS Xmm2, [ EAx ].Remap_Matrix.Value2x2
          MovSS Xmm3, [ EAx ].Remap_Matrix.Value2x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ EDi ].Remap_Matrix.Value2x0, Xmm0
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          MovSS Xmm0, [ EAx ].Remap_Matrix.Value3x0
          MovSS Xmm1, [ EAx ].Remap_Matrix.Value3x1
          MovSS Xmm2, [ EAx ].Remap_Matrix.Value3x2
          MovSS Xmm3, [ EAx ].Remap_Matrix.Value3x3
          ShufPS Xmm0, Xmm0, 0
          ShufPS Xmm1, Xmm1, 0
          ShufPS Xmm2, Xmm2, 0
          ShufPS Xmm3, Xmm3, 0
          MulPS Xmm0, Xmm4
          MulPS Xmm1, Xmm5
          MulPS Xmm2, Xmm6
          MulPS Xmm3, Xmm7
          AddPS Xmm0, Xmm1
          AddPS Xmm2, Xmm3
          AddPS Xmm0, Xmm2
          MovUPS [ EDi ].Remap_Matrix.Value3x0, Xmm0
         {$Else}
          Db $0F, $10, $23           { MovUPS Xmm4,[EBx].Remap_Matrix.Value0x0 }
          Db $0F, $10, $6B, 16       { MovUPS Xmm5,[EBx].Remap_Matrix.Value1x0 }
          Db $0F, $10, $73, 32       { MovUPS Xmm6,[EBx].Remap_Matrix.Value2x0 }
          Db $0F, $10, $7B, 48       { MovUPS Xmm7,[EBx].Remap_Matrix.Value3x0 }
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          Db $F3, $0F, $10, $00      { MovSS Xmm0,[EAx].Remap_Matrix.Value0x0 }
          Db $F3, $0F, $10, $48, 4   { MovSS Xmm1,[EAx].Remap_Matrix.Value0x1 }
          Db $F3, $0F, $10, $50, 8   { MovSS Xmm2,[EAx].Remap_Matrix.Value0x2 }
          Db $F3, $0F, $10, $58, 12  { MovSS Xmm3,[EAx].Remap_Matrix.Value0x3 }
          Db $0F, $C6, $C0, 0        { ShufPS Xmm0,Xmm0,0 }
          Db $0F, $C6, $C9, 0        { ShufPS Xmm1,Xmm1,0 }
          Db $0F, $C6, $D2, 0        { ShufPS Xmm2,Xmm2,0 }
          Db $0F, $C6, $DB, 0        { ShufPS Xmm3,Xmm3,0 }
          Db $0F, $59, $C4           { MulPS Xmm0,Xmm4 }
          Db $0F, $59, $CD           { MulPS Xmm1,Xmm5 }
          Db $0F, $59, $D6           { MulPS Xmm2,Xmm6 }
          Db $0F, $59, $DF           { MulPS Xmm3,Xmm7 }
          Db $0F, $58, $C1           { AddPS Xmm0,Xmm1 }
          Db $0F, $58, $D3           { AddPS Xmm2,Xmm3 }
          Db $0F, $58, $C2           { AddPS Xmm0,Xmm2 }
          Db $0F, $11, $07           { MovUPS [EDi].Remap_Matrix.Value0x0,Xmm0 }
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          Db $F3, $0F, $10, $40, 16  { MovSS Xmm0,[EAx].Remap_Matrix.Value1x0 }
          Db $F3, $0F, $10, $48, 20  { MovSS Xmm1,[EAx].Remap_Matrix.Value1x1 }
          Db $F3, $0F, $10, $50, 24  { MovSS Xmm2,[EAx].Remap_Matrix.Value1x2 }
          Db $F3, $0F, $10, $58, 28  { MovSS Xmm3,[EAx].Remap_Matrix.Value1x3 }
          Db $0F, $C6, $C0, 0        { ShufPS Xmm0,Xmm0,0 }
          Db $0F, $C6, $C9, 0        { ShufPS Xmm1,Xmm1,0 }
          Db $0F, $C6, $D2, 0        { ShufPS Xmm2,Xmm2,0 }
          Db $0F, $C6, $DB, 0        { ShufPS Xmm3,Xmm3,0 }
          Db $0F, $59, $C4           { MulPS Xmm0,Xmm4 }
          Db $0F, $59, $CD           { MulPS Xmm1,Xmm5 }
          Db $0F, $59, $D6           { MulPS Xmm2,Xmm6 }
          Db $0F, $59, $DF           { MulPS Xmm3,Xmm7 }
          Db $0F, $58, $C1           { AddPS Xmm0,Xmm1 }
          Db $0F, $58, $D3           { AddPS Xmm2,Xmm3 }
          Db $0F, $58, $C2           { AddPS Xmm0,Xmm2 }
          Db $0F, $11, $47, 16       { MovUPS [EDi].Remap_Matrix.Value1x0,Xmm0 }
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          Db $F3, $0F, $10, $40, 32  { MovSS Xmm0,[EAx].Remap_Matrix.Value2x0 }
          Db $F3, $0F, $10, $48, 36  { MovSS Xmm1,[EAx].Remap_Matrix.Value2x1 }
          Db $F3, $0F, $10, $50, 40  { MovSS Xmm2,[EAx].Remap_Matrix.Value2x2 }
          Db $F3, $0F, $10, $58, 44  { MovSS Xmm3,[EAx].Remap_Matrix.Value2x3 }
          Db $0F, $C6, $C0, 0        { ShufPS Xmm0,Xmm0,0 }
          Db $0F, $C6, $C9, 0        { ShufPS Xmm1,Xmm1,0 }
          Db $0F, $C6, $D2, 0        { ShufPS Xmm2,Xmm2,0 }
          Db $0F, $C6, $DB, 0        { ShufPS Xmm3,Xmm3,0 }
          Db $0F, $59, $C4           { MulPS Xmm0,Xmm4 }
          Db $0F, $59, $CD           { MulPS Xmm1,Xmm5 }
          Db $0F, $59, $D6           { MulPS Xmm2,Xmm6 }
          Db $0F, $59, $DF           { MulPS Xmm3,Xmm7 }
          Db $0F, $58, $C1           { AddPS Xmm0,Xmm1 }
          Db $0F, $58, $D3           { AddPS Xmm2, Xmm3 }
          Db $0F, $58, $C2           { AddPS Xmm0,Xmm2 }
          Db $0F, $11, $47, 32       { MovUPS [EDi].Remap_Matrix.Value2x0,Xmm0 }
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          Db $F3, $0F, $10, $40, 48  { MovSS Xmm0,[EAx].Remap_Matrix.Value3x0 }
          Db $F3, $0F, $10, $48, 52  { MovSS Xmm1,[EAx].Remap_Matrix.Value3x1 }
          Db $F3, $0F, $10, $50, 56  { MovSS Xmm2,[EAx].Remap_Matrix.Value3x2 }
          Db $F3, $0F, $10, $58, 60  { MovSS Xmm3,[EAx].Remap_Matrix.Value3x3 }
          Db $0F, $C6, $C0, 0        { ShufPS Xmm0,Xmm0,0 }
          Db $0F, $C6, $C9, 0        { ShufPS Xmm1,Xmm1,0 }
          Db $0F, $C6, $D2, 0        { ShufPS Xmm2,Xmm2,0 }
          Db $0F, $C6, $DB, 0        { ShufPS Xmm3,Xmm3,0 }
          Db $0F, $59, $C4           { MulPS Xmm0,Xmm4 }
          Db $0F, $59, $CD           { MulPS Xmm1,Xmm5 }
          Db $0F, $59, $D6           { MulPS Xmm2,Xmm6 }
          Db $0F, $59, $DF           { MulPS Xmm3,Xmm7 }
          Db $0F, $58, $C1           { AddPS Xmm0,Xmm1 }
          Db $0F, $58, $D3           { AddPS Xmm2, Xmm3 }
          Db $0F, $58, $C2           { AddPS Xmm0,Xmm2 }
          Db $0F, $11, $47, 48       { MovUPS [EDi].Remap_Matrix.Value3x0,Xmm0 }
         {$EndIf} {SSE}
         { Done, clean up }
          Pop EDi
          Pop EBx
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
{revised}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Matrix Multiply *)  {SSE=3}
    Procedure Matrix_Multiply_SSE_Double( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov RBx, B
          Mov RDx, My_Result
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value0x0
          MovUPD Xmm0, [ RBx ].Remap_Matrix.Value0x0
          MovUPD Xmm1, [ RBx ].Remap_Matrix.Value0x2
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value0x1
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value1x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value1x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value0x2
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value2x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value2x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value0x3
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value3x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value3x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ RDx ].Remap_Matrix.Value0x0, Xmm0
          MovUPD [ RDx ].Remap_Matrix.Value0x2, Xmm1
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value1x0
          MovUPD Xmm0, [ RBx ].Remap_Matrix.Value0x0
          MovUPD Xmm1, [ RBx ].Remap_Matrix.Value0x2
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value1x1
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value1x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value1x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value1x2
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value2x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value2x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value1x3
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value3x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value3x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ RDx ].Remap_Matrix.Value1x0, Xmm0
          MovUPD [ RDx ].Remap_Matrix.Value1x2, Xmm1
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value2x0
          MovUPD Xmm0, [ RBx ].Remap_Matrix.Value0x0
          MovUPD Xmm1, [ RBx ].Remap_Matrix.Value0x2
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value2x1
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value1x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value1x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value2x2
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value2x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value2x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value2x3
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value3x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value3x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ RDx ].Remap_Matrix.Value2x0, Xmm0
          MovUPD [ RDx ].Remap_Matrix.Value2x2, Xmm1
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value3x0
          MovUPD Xmm0, [ RBx ].Remap_Matrix.Value0x0
          MovUPD Xmm1, [ RBx ].Remap_Matrix.Value0x2
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value3x1
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value1x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value1x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value3x2
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value2x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value2x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ RAx ].Remap_Matrix.Value3x3
          MovUPD Xmm3, [ RBx ].Remap_Matrix.Value3x0
          MovUPD Xmm4, [ RBx ].Remap_Matrix.Value3x2
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ RDx ].Remap_Matrix.Value3x0, Xmm0
          MovUPD [ RDx ].Remap_Matrix.Value3x2, Xmm1
        End [ 'RAx', 'RBx', 'RDx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov EAx, A
          Mov EBx, B
          Mov EDi, My_Result
         {$IfDef KnowSSE}
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ EAx + 0 ]
          MovUPD Xmm0, [ EBx + 0 ]
          MovUPD Xmm1, [ EBx + 16 ]
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ EAx + 8 ]
          MovUPD Xmm3, [ EBx + 32 ]
          MovUPD Xmm4, [ EBx + 48 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 16 ]
          MovUPD Xmm3, [ EBx + 64 ]
          MovUPD Xmm4, [ EBx + 80 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 24 ]
          MovUPD Xmm3, [ EBx + 96 ]
          MovUPD Xmm4, [ EBx + 112 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ EDi + 0 ], Xmm0
          MovUPD [ EDi + 16 ], Xmm1
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ EAx + 32 ]
          MovUPD Xmm0, [ EBx + 0 ]
          MovUPD Xmm1, [ EBx + 16 ]
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ EAx + 40 ]
          MovUPD Xmm3, [ EBx + 32 ]
          MovUPD Xmm4, [ EBx + 48 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 48 ]
          MovUPD Xmm3, [ EBx + 64 ]
          MovUPD Xmm4, [ EBx + 80 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 56 ]
          MovUPD Xmm3, [ EBx + 96 ]
          MovUPD Xmm4, [ EBx + 112 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ EDi + 32 ], Xmm0
          MovUPD [ EDi + 48 ], Xmm1
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ EAx + 64 ]
          MovUPD Xmm0, [ EBx + 0 ]
          MovUPD Xmm1, [ EBx + 16 ]
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ EAx + 72 ]
          MovUPD Xmm3, [ EBx + 32 ]
          MovUPD Xmm4, [ EBx + 48 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 80 ]
          MovUPD Xmm3, [ EBx + 64 ]
          MovUPD Xmm4, [ EBx + 80 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 88 ]
          MovUPD Xmm3, [ EBx + 96 ]
          MovUPD Xmm4, [ EBx + 112 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ EDi + 64 ], Xmm0
          MovUPD [ EDi + 80 ], Xmm1
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          MovDDup Xmm2, [ EAx + 96 ]
          MovUPD Xmm0, [ EBx + 0 ]
          MovUPD Xmm1, [ EBx + 16 ]
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovDDup Xmm2, [ EAx + 104 ]
          MovUPD Xmm3, [ EBx + 32 ]
          MovUPD Xmm4, [ EBx + 48 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 112 ]
          MovUPD Xmm3, [ EBx + 64 ]
          MovUPD Xmm4, [ EBx + 80 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovDDup Xmm2, [ EAx + 120 ]
          MovUPD Xmm3, [ EBx + 96 ]
          MovUPD Xmm4, [ EBx + 112 ]
          MulPD Xmm3, Xmm2
          MulPD Xmm4, Xmm2
          AddPD Xmm0, Xmm3
          AddPD Xmm1, Xmm4
          MovUPD [ EDi + 96 ], Xmm0
          MovUPD [ EDi + 112 ], Xmm1
         {$Else}
          Db $F2, $0F, $12, $10       { MovDDup Xmm2,[EAx] }
          Db $66, $0F, $10, $03       { MovUPD Xmm0,[EBx] }
          Db $66, $0F, $10, $4B, 16   { MovUPD Xmm1,[EBx+16] }
          Db $66, $0F, $59, $C2       { MulPD Xmm0,Xmm2 }
          Db $66, $0F, $59, $CA       { MulPD Xmm1,Xmm2 }
          Db $F2, $0F, $12, $50, 8    { MovDDup Xmm2,[EAx+8] }
          Db $66, $0F, $10, $5B, 32   { MovUPD Xmm3,[EBx+32] }
          Db $66, $0F, $10, $63, 48   { MovUPD Xmm4,[EBx+48] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 16   { MovDDup Xmm2,[EAx+16] }
          Db $66, $0F, $10, $5B, 64   { MovUPD Xmm3,[EBx+64] }
          Db $66, $0F, $10, $63, 80   { MovUPD Xmm4,[EBx+80] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 24   { MovDDup Xmm2,[EAx+24] }
          Db $66, $0F, $10, $5B, 96   { MovUPD Xmm3,[EBx+96] }
          Db $66, $0F, $10, $63, 112  { MovUPD Xmm4,[EBx+112] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $66, $0F, $11, $07       { MovUPD [EDi],Xmm0 }
          Db $66, $0F, $11, $4F, 16   { MovUPD [EDi+16],Xmm1 }
          Db $F2, $0F, $12, $50, 32   { MovDDup Xmm2,[EAx+32] }
          Db $66, $0F, $10, $03       { MovUPD Xmm0,[EBx] }
          Db $66, $0F, $10, $4B, 16   { MovUPD Xmm1,[EBx+16 ] }
          Db $66, $0F, $59, $C2       { MulPD Xmm0,Xmm2 }
          Db $66, $0F, $59, $CA       { MulPD Xmm1,Xmm2 }
          Db $F2, $0F, $12, $50, 40   { MovDDup Xmm2,[EAx+40] }
          Db $66, $0F, $10, $5B, 32   { MovUPD Xmm3,[EBx+32 ] }
          Db $66, $0F, $10, $63, 48   { MovUPD Xmm4,[EBx+48 ] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 48   { MovDDup Xmm2,[EAx+48] }
          Db $66, $0F, $10, $5B, 64   { MovUPD Xmm3,[EBx+64] }
          Db $66, $0F, $10, $63, 80   { MovUPD Xmm4,[EBx+80] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 56   { MovDDup Xmm2,[EAx+56] }
          Db $66, $0F, $10, $5B, 96   { MovUPD Xmm3,[EBx+96] }
          Db $66, $0F, $10, $63, 112  { MovUPD Xmm4,[EBx+112] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $66, $0F, $11, $47, 32   { MovUPD [EDi+32],Xmm0 }
          Db $66, $0F, $11, $4F, 48   { MovUPD [EDi+48],Xmm1 }
          Db $F2, $0F, $12, $50, 64   { MovDDup Xmm2,[EAx+64] }
          Db $66, $0F, $10, $03       { MovUPD Xmm0,[EBx] }
          Db $66, $0F, $10, $4B, 16   { MovUPD Xmm1,[EBx+16] }
          Db $66, $0F, $59, $C2       { MulPD Xmm0,Xmm2 }
          Db $66, $0F, $59, $CA       { MulPD Xmm1,Xmm2 }
          Db $F2, $0F, $12, $50, 72   { MovDDup Xmm2,[EAx+72] }
          Db $66, $0F, $10, $5B, 32   { MovUPD Xmm3,[EBx+32] }
          Db $66, $0F, $10, $63, 48   { MovUPD Xmm4,[EBx+48] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 80   { MovDDup Xmm2,[EAx+80] }
          Db $66, $0F, $10, $5B, 64   { MovUPD Xmm3,[EBx+64] }
          Db $66, $0F, $10, $63, 80   { MovUPD Xmm4,[EBx+80] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 88   { MovDDup Xmm2,[EAx+88] }
          Db $66, $0F, $10, $5B, 96   { MovUPD Xmm3,[EBx+96] }
          Db $66, $0F, $10, $63, 112  { MovUPD Xmm4,[EBx+112] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $66, $0F, $11, $47, 64   { MovUPD [EDi+64],Xmm0 }
          Db $66, $0F, $11, $4F, 80   { MovUPD [EDi+80],Xmm1 }
          Db $F2, $0F, $12, $50, 96   { MovDDup Xmm2,[EAx+96] }
          Db $66, $0F, $10, $03       { MovUPD Xmm0,[EBx] }
          Db $66, $0F, $10, $4B, 16   { MovUPD Xmm1,[EBx+16] }
          Db $66, $0F, $59, $C2       { MulPD Xmm0,Xmm2 }
          Db $66, $0F, $59, $CA       { MulPD Xmm1,Xmm2 }
          Db $F2, $0F, $12, $50, 104  { MovDDup Xmm2,[EAx+104] }
          Db $66, $0F, $10, $5B, 32   { MovUPD Xmm3,[EBx+32] }
          Db $66, $0F, $10, $63, 48   { MovUPD Xmm4,[EBx+48] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 112  { MovDDup Xmm2,[EAx+112] }
          Db $66, $0F, $10, $5B, 64   { MovUPD Xmm3,[EBx+64] }
          Db $66, $0F, $10, $63, 80   { MovUPD Xmm4,[EBx+80] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $F2, $0F, $12, $50, 120  { MovDDup Xmm2,[EAx+120] }
          Db $66, $0F, $10, $5B, 96   { MovUPD Xmm3,[EBx+96] }
          Db $66, $0F, $10, $63, 112  { MovUPD Xmm4,[EBx+112] }
          Db $66, $0F, $59, $DA       { MulPD Xmm3,Xmm2 }
          Db $66, $0F, $59, $E2       { MulPD Xmm4,Xmm2 }
          Db $66, $0F, $58, $C3       { AddPD Xmm0,Xmm3 }
          Db $66, $0F, $58, $CC       { AddPD Xmm1,Xmm4 }
          Db $66, $0F, $11, $47, 96   { MovUPD [EDi+96],Xmm0 }
          Db $66, $0F, $11, $4F, 112  { MovUPD [EDi+112],Xmm1 }
         {$EndIf} {SSE}
          Pop EDi
          Pop EBx
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The FMA single precision version of Matrix Multiply *) { FMA = 1 }
    Procedure Matrix_Multiply_FMA_Single( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_FMA_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov R8, B
          Mov R9, My_Result
         { All 4 Rows at same time, saves lots of time & no loops too }
          MovUPS Xmm4, [ R8 ].Remap_Matrix.Value0x0
          MovUPS Xmm5, [ R8 ].Remap_Matrix.Value1x0
          MovUPS Xmm6, [ R8 ].Remap_Matrix.Value2x0
          MovUPS Xmm7, [ R8 ].Remap_Matrix.Value3x0
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, dword ptr [ RAx ].Remap_Matrix.Value0x0
          VBroadcastSS Xmm1, dword ptr [ RAx ].Remap_Matrix.Value0x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, dword ptr [ RAx ].Remap_Matrix.Value0x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, dword ptr [ RAx ].Remap_Matrix.Value0x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ R9 ].Remap_Matrix.Value0x0, Xmm0
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, dword ptr [ RAx ].Remap_Matrix.Value1x0
          VBroadcastSS Xmm1, dword ptr [ RAx ].Remap_Matrix.Value1x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, dword ptr [ RAx ].Remap_Matrix.Value1x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, dword ptr [ RAx ].Remap_Matrix.Value1x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ R9 ].Remap_Matrix.Value1x0, Xmm0
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, dword ptr [ RAx ].Remap_Matrix.Value2x0
          VBroadcastSS Xmm1, dword ptr [ RAx ].Remap_Matrix.Value2x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, dword ptr [ RAx ].Remap_Matrix.Value2x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, dword ptr [ RAx ].Remap_Matrix.Value2x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ R9 ].Remap_Matrix.Value2x0, Xmm0
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, dword ptr [ RAx ].Remap_Matrix.Value3x0
          VBroadcastSS Xmm1, dword ptr [ RAx ].Remap_Matrix.Value3x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, dword ptr [ RAx ].Remap_Matrix.Value3x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, dword ptr [ RAx ].Remap_Matrix.Value3x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ R9 ].Remap_Matrix.Value3x0, Xmm0
        End [ 'RAx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5', 'Xmm6', 'Xmm7' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push EDi
          Mov EAx, B
          Mov EDi, My_Result
         {$IfDef KnowAVX}
          MovUPS Xmm4, [ EAx ].Remap_Matrix.Value0x0
          MovUPS Xmm5, [ EAx ].Remap_Matrix.Value1x0
          MovUPS Xmm6, [ EAx ].Remap_Matrix.Value2x0
          MovUPS Xmm7, [ EAx ].Remap_Matrix.Value3x0
          Mov EAx, A
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, [ EAx ].Remap_Matrix.Value0x0
          VBroadcastSS Xmm1, [ EAx ].Remap_Matrix.Value0x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, [ EAx ].Remap_Matrix.Value0x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, [ EAx ].Remap_Matrix.Value0x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ EDi ].Remap_Matrix.Value0x0, Xmm0
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, [ EAx ].Remap_Matrix.Value1x0
          VBroadcastSS Xmm1, [ EAx ].Remap_Matrix.Value1x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, [ EAx ].Remap_Matrix.Value1x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, [ EAx ].Remap_Matrix.Value1x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ EDi ].Remap_Matrix.Value1x0, Xmm0
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, [ EAx ].Remap_Matrix.Value2x0
          VBroadcastSS Xmm1, [ EAx ].Remap_Matrix.Value2x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, [ EAx ].Remap_Matrix.Value2x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, [ EAx ].Remap_Matrix.Value2x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ EDi ].Remap_Matrix.Value2x0, Xmm0
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          VBroadcastSS Xmm0, [ EAx ].Remap_Matrix.Value3x0
          VBroadcastSS Xmm1, [ EAx ].Remap_Matrix.Value3x1
          MulPS Xmm0, Xmm4
          VBroadcastSS Xmm2, [ EAx ].Remap_Matrix.Value3x2
          VFMAdd231PS Xmm0, Xmm1, Xmm5
          VBroadcastSS Xmm3, [ EAx ].Remap_Matrix.Value3x3
          VFMAdd231PS Xmm0, Xmm2, Xmm6
          VFMAdd231PS Xmm0, Xmm3, Xmm7
          MovUPS [ EDi ].Remap_Matrix.Value3x0, Xmm0
         {$Else}
          Db $0F, $10, $20                { MovUPS Xmm4,[EAx].Remap_Matrix.Value0x0 }
          Db $0F, $10, $68, 16            { MovUPS Xmm5,[EAx].Remap_Matrix.Value1x0 }
          Db $0F, $10, $70, 32            { MovUPS Xmm6,[EAx].Remap_Matrix.Value2x0 }
          Db $0F, $10, $78, 48            { MovUPS Xmm7,[EAx].Remap_Matrix.Value3x0 }
          Mov EAx, A
          Db $C4, $E2, $79, $18, $00      { VBroadcastSS Xmm0,[EAx].Remap_Matrix.Value0x0 }
          Db $C4, $E2, $79, $18, $48, 4   { VBroadcastSS Xmm1,[EAx].Remap_Matrix.Value0x1 }
          Db $0F, $59, $C4                { MulPS Xmm0,Xmm4 }
          Db $C4, $E2, $79, $18, $50, 8   { VBroadcastSS Xmm2,[EAx].Remap_Matrix.Value0x2 }
          Db $C4, $E2, $71, $B8, $C5      { VFMAdd231PS Xmm0,Xmm1,Xmm5 }
          Db $C4, $E2, $79, $18, $58, 12  { VBroadcastSS Xmm3,[EAx].Remap_Matrix.Value0x3 }
          Db $C4, $E2, $69, $B8, $C6      { VFMAdd231PS Xmm0,Xmm2,Xmm6 }
          Db $C4, $E2, $61, $B8, $C7      { VFMAdd231PS Xmm0,Xmm3,Xmm7 }
          Db $0F, $11, $07                { MovUPS [EDi].Remap_Matrix.Value0x0, Xmm0 }
          Db $C4, $E2, $79, $18, $40, 16  { VBroadcastSS Xmm0,[EAx].Remap_Matrix.Value1x0 }
          Db $C4, $E2, $79, $18, $48, 20  { VBroadcastSS Xmm1,[EAx].Remap_Matrix.Value1x1 }
          Db $0F, $59, $C4                { MulPS Xmm0,Xmm4 }
          Db $C4, $E2, $79, $18, $50, 24  { VBroadcastSS Xmm2,[EAx].Remap_Matrix.Value1x2 }
          Db $C4, $E2, $71, $B8, $C5      { VFMAdd231PS Xmm0,Xmm1,Xmm5 }
          Db $C4, $E2, $79, $18, $58, 28  { VBroadcastSS Xmm3,[EAx].Remap_Matrix.Value1x3 }
          Db $C4, $E2, $69, $B8, $C6      { VFMAdd231PS Xmm0,Xmm2,Xmm6 }
          Db $C4, $E2, $61, $B8, $C7      { VFMAdd231PS Xmm0,Xmm3,Xmm7 }
          Db $0F, $11, $47, 16            { MovUPS [EDi].Remap_Matrix.Value1x0,Xmm0 }
          Db $C4, $E2, $79, $18, $40, 32  { VBroadcastSS Xmm0,[EAx].Remap_Matrix.Value2x0 }
          Db $C4, $E2, $79, $18, $48, 36  { VBroadcastSS Xmm1,[EAx].Remap_Matrix.Value2x1 }
          Db $0F, $59, $C4                { MulPS Xmm0,Xmm4 }
          Db $C4, $E2, $79, $18, $50, 40  { VBroadcastSS Xmm2,[EAx].Remap_Matrix.Value2x2 }
          Db $C4, $E2, $71, $B8, $C5      { VFMAdd231PS Xmm0,Xmm1,Xmm5 }
          Db $C4, $E2, $79, $18, $58, 44  { VBroadcastSS Xmm3, [EAx].Remap_Matrix.Value2x3 }
          Db $C4, $E2, $69, $B8, $C6      { VFMAdd231PS Xmm0,Xmm2,Xmm6 }
          Db $C4, $E2, $61, $B8, $C7      { VFMAdd231PS Xmm0,Xmm3,Xmm7 }
          Db $0F, $11, $47, 32            { MovUPS [EDi].Remap_Matrix.Value2x0,Xmm0 }
          Db $C4, $E2, $79, $18, $40, 48  { VBroadcastSS Xmm0,[EAx].Remap_Matrix.Value3x0 }
          Db $C4, $E2, $79, $18, $48, 52  { VBroadcastSS Xmm1,[EAx].Remap_Matrix.Value3x1 }
          Db $0F, $59, $C4                { MulPS Xmm0,Xmm4 }
          Db $C4, $E2, $79, $18, $50, 56  { VBroadcastSS Xmm2,[EAx].Remap_Matrix.Value3x2 }
          Db $C4, $E2, $71, $B8, $C5      { VFMAdd231PS Xmm0,Xmm1,Xmm5 }
          Db $C4, $E2, $79, $18, $58, 60  { VBroadcastSS Xmm3,[EAx].Remap_Matrix.Value3x3 }
          Db $C4, $E2, $69, $B8, $C6      { VFMAdd231PS Xmm0,Xmm2,Xmm6 }
          Db $C4, $E2, $61, $B8, $C7      { VFMAdd231PS Xmm0,Xmm3,Xmm7 }
          Db $0F, $11, $47, 48            { MovUPS [EDi].Remap_Matrix.Value3x0,Xmm0 }
         {$EndIf}
          Pop EDi
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of Matrix Multiply *)  {AVX=1}
    Procedure Matrix_Multiply_AVX_Double( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { All 4 Rows at same time, saves lots of time & no loops too }
          Mov R9, A
          Mov R8, B
          Mov R10, My_Result
          VMovUPD Ymm0, [ R8 ].Remap_Matrix.Value0x0
          VMovUPD Ymm1, [ R8 ].Remap_Matrix.Value1x0
          VMovUPD Ymm2, [ R8 ].Remap_Matrix.Value2x0
          VMovUPD Ymm3, [ R8 ].Remap_Matrix.Value3x0
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ R9 + 0 ]
          VBroadcastSD Ymm5, [ R9 + 8 ]
          VBroadcastSD Ymm6, [ R9 + 16 ]
          VBroadcastSD Ymm7, [ R9 + 24 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VMulPD Ymm5, Ymm5, Ymm1
          VMulPD Ymm6, Ymm6, Ymm2
          VMulPD Ymm7, Ymm7, Ymm3
          VAddPD Ymm4, Ymm4, Ymm5
          VAddPD Ymm6, Ymm6, Ymm7
          VAddPD Ymm4, Ymm4, Ymm6
          VMovUPD [ R10 ].Remap_Matrix.Value0x0, Ymm4
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ R9 + 32 ]
          VBroadcastSD Ymm5, [ R9 + 40 ]
          VBroadcastSD Ymm6, [ R9 + 48 ]
          VBroadcastSD Ymm7, [ R9 + 56 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VMulPD Ymm5, Ymm5, Ymm1
          VMulPD Ymm6, Ymm6, Ymm2
          VMulPD Ymm7, Ymm7, Ymm3
          VAddPD Ymm4, Ymm4, Ymm5
          VAddPD Ymm6, Ymm6, Ymm7
          VAddPD Ymm4, Ymm4, Ymm6
          VMovUPD [ R10 ].Remap_Matrix.Value1x0, Ymm4
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ R9 + 64 ]
          VBroadcastSD Ymm5, [ R9 + 72 ]
          VBroadcastSD Ymm6, [ R9 + 80 ]
          VBroadcastSD Ymm7, [ R9 + 88 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VMulPD Ymm5, Ymm5, Ymm1
          VMulPD Ymm6, Ymm6, Ymm2
          VMulPD Ymm7, Ymm7, Ymm3
          VAddPD Ymm4, Ymm4, Ymm5
          VAddPD Ymm6, Ymm6, Ymm7
          VAddPD Ymm4, Ymm4, Ymm6
          VMovUPD [ R10 ].Remap_Matrix.Value2x0, Ymm4
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ R9 + 96 ]
          VBroadcastSD Ymm5, [ R9 + 104 ]
          VBroadcastSD Ymm6, [ R9 + 112 ]
          VBroadcastSD Ymm7, [ R9 + 120 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VMulPD Ymm5, Ymm5, Ymm1
          VMulPD Ymm6, Ymm6, Ymm2
          VMulPD Ymm7, Ymm7, Ymm3
          VAddPD Ymm4, Ymm4, Ymm5
          VAddPD Ymm6, Ymm6, Ymm7
          VAddPD Ymm4, Ymm4, Ymm6
          VMovUPD [ R10 ].Remap_Matrix.Value3x0, Ymm4
        End [ 'R8', 'R9', 'R10', 'Ymm0', 'Ymm1', 'Ymm2', 'Ymm3', 'Ymm4', 'Ymm5', 'Ymm6', 'Ymm7' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push EDi
         { All 4 Rows at same time, saves lots of time & no loops too }
          Mov EAx, B
          Mov EDi, My_Result
         {$IfDef KnowAVX}
          VMovUPD Ymm4, [ EAx ].Remap_Matrix.Value0x0
          VMovUPD Ymm5, [ EAx ].Remap_Matrix.Value1x0
          VMovUPD Ymm6, [ EAx ].Remap_Matrix.Value2x0
          VMovUPD Ymm7, [ EAx ].Remap_Matrix.Value3x0
         {$Else}
          Db $C5, $FD, $10, $20      { VMovUPD Ymm4,[EAx].Remap_Matrix.Value0x0 }
          Db $C5, $FD, $10, $68, 32  { VMovUPD Ymm5,[EAx].Remap_Matrix.Value1x0 }
          Db $C5, $FD, $10, $70, 64  { VMovUPD Ymm6,[EAx].Remap_Matrix.Value2x0 }
          Db $C5, $FD, $10, $78, 96  { VMovUPD Ymm7,[EAx].Remap_Matrix.Value3x0 }
         {$EndIf} {AVX}
          Mov EAx, A
         {$IfDef KnowAVX}
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm0, [ EAx + 0 ]   {.Remap_Matrix.Value0x0}
          VBroadcastSD Ymm1, [ EAx + 8 ]   {.Remap_Matrix.Value0x1}
          VBroadcastSD Ymm2, [ EAx + 16 ]  {.Remap_Matrix.Value0x2}
          VBroadcastSD Ymm3, [ EAx + 24 ]  {.Remap_Matrix.Value0x3}
          VMulPD Ymm0, Ymm0, Ymm4
          VMulPD Ymm1, Ymm1, Ymm5
          VMulPD Ymm2, Ymm2, Ymm6
          VMulPD Ymm3, Ymm3, Ymm7
          VAddPD Ymm0, Ymm0, Ymm1
          VAddPD Ymm2, Ymm2, Ymm3
          VAddPD Ymm0, Ymm0, Ymm2
          VMovUPD [ EDi + 0 ], Ymm0
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm0, [ EAx + 32 ]  {.Remap_Matrix.Value1x0}
          VBroadcastSD Ymm1, [ EAx + 40 ]  {.Remap_Matrix.Value1x1}
          VBroadcastSD Ymm2, [ EAx + 48 ]  {.Remap_Matrix.Value1x2}
          VBroadcastSD Ymm3, [ EAx + 56 ]  {.Remap_Matrix.Value1x3}
          VMulPD Ymm0, Ymm0, Ymm4
          VMulPD Ymm1, Ymm1, Ymm5
          VMulPD Ymm2, Ymm2, Ymm6
          VMulPD Ymm3, Ymm3, Ymm7
          VAddPD Ymm0, Ymm0, Ymm1
          VAddPD Ymm2, Ymm2, Ymm3
          VAddPD Ymm0, Ymm0, Ymm2
          VMovUPD [ EDi + 32 ], Ymm0
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm0, [ EAx + 64 ]  {.Remap_Matrix.Value2x0}
          VBroadcastSD Ymm1, [ EAx + 72 ]  {.Remap_Matrix.Value2x1}
          VBroadcastSD Ymm2, [ EAx + 80 ]  {.Remap_Matrix.Value2x2}
          VBroadcastSD Ymm3, [ EAx + 88 ]  {.Remap_Matrix.Value2x3}
          VMulPD Ymm0, Ymm0, Ymm4
          VMulPD Ymm1, Ymm1, Ymm5
          VMulPD Ymm2, Ymm2, Ymm6
          VMulPD Ymm3, Ymm3, Ymm7
          VAddPD Ymm0, Ymm0, Ymm1
          VAddPD Ymm2, Ymm2, Ymm3
          VAddPD Ymm0, Ymm0, Ymm2
          VMovUPD [ EDi + 64 ], Ymm0
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm0, [ EAx + 96 ]   {.Remap_Matrix.Value3x0}
          VBroadcastSD Ymm1, [ EAx + 104 ]  {.Remap_Matrix.Value3x1}
          VBroadcastSD Ymm2, [ EAx + 112 ]  {.Remap_Matrix.Value3x2}
          VBroadcastSD Ymm3, [ EAx + 120 ]  {.Remap_Matrix.Value3x3}
          VMulPD Ymm0, Ymm0, Ymm4
          VMulPD Ymm1, Ymm1, Ymm5
          VMulPD Ymm2, Ymm2, Ymm6
          VMulPD Ymm3, Ymm3, Ymm7
          VAddPD Ymm0, Ymm0, Ymm1
          VAddPD Ymm2, Ymm2, Ymm3
          VAddPD Ymm0, Ymm0, Ymm2
          VMovUPD [ EDi + 96 ], Ymm0
         {$Else}
          Db $C4, $E2, $7D, $19, $00       { VBroadcastSD Ymm0,[EAx].Remap_Matrix.Value0x0 }
          Db $C4, $E2, $7D, $19, $48, 8    { VBroadcastSD Ymm1,[EAx].Remap_Matrix.Value0x1 }
          Db $C4, $E2, $7D, $19, $50, 16   { VBroadcastSD Ymm2,[EAx].Remap_Matrix.Value0x2 }
          Db $C4, $E2, $7D, $19, $58, 24   { VBroadcastSD Ymm3,[EAx].Remap_Matrix.Value0x3 }
          Db $C5, $FD, $59, $C4            { VMulPD Ymm0,Ymm0,Ymm4 }
          Db $C5, $F5, $59, $CD            { VMulPD Ymm1,Ymm1,Ymm5 }
          Db $C5, $ED, $59, $D6            { VMulPD Ymm2,Ymm2,Ymm6 }
          Db $C5, $E5, $59, $DF            { VMulPD Ymm3,Ymm3,Ymm7 }
          Db $C5, $FD, $58, $C1            { VAddPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $ED, $58, $D3            { VAddPD Ymm2,Ymm2,Ymm3 }
          Db $C5, $FD, $58, $C2            { VAddPD Ymm0,Ymm0,Ymm2 }
          Db $C5, $FD, $11, $07            { VMovUPD [EDi],Ymm0 }
          Db $C4, $E2, $7D, $19, $40, 32   { VBroadcastSD Ymm0,[EAx].Remap_Matrix.Value1x0 }
          Db $C4, $E2, $7D, $19, $48, 40   { VBroadcastSD Ymm1,[EAx].Remap_Matrix.Value1x1 }
          Db $C4, $E2, $7D, $19, $50, 48   { VBroadcastSD Ymm2,[EAx].Remap_Matrix.Value1x2 }
          Db $C4, $E2, $7D, $19, $58, 56   { VBroadcastSD Ymm3,[EAx].Remap_Matrix.Value1x3 }
          Db $C5, $FD, $59, $C4            { VMulPD Ymm0,Ymm0,Ymm4 }
          Db $C5, $F5, $59, $CD            { VMulPD Ymm1,Ymm1,Ymm5 }
          Db $C5, $ED, $59, $D6            { VMulPD Ymm2,Ymm2,Ymm6 }
          Db $C5, $E5, $59, $DF            { VMulPD Ymm3,Ymm3,Ymm7 }
          Db $C5, $FD, $58, $C1            { VAddPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $ED, $58, $D3            { VAddPD Ymm2,Ymm2,Ymm3 }
          Db $C5, $FD, $58, $C2            { VAddPD Ymm0,Ymm0,Ymm2 }
          Db $C5, $FD, $11, $47, 32        { VMovUPD [EDi].Remap_Matrix.Value1x0,Ymm0 }
          Db $C4, $E2, $7D, $19, $40, 64   { VBroadcastSD Ymm0,[EAx].Remap_Matrix.Value2x0 }
          Db $C4, $E2, $7D, $19, $48, 72   { VBroadcastSD Ymm1,[EAx].Remap_Matrix.Value2x1 }
          Db $C4, $E2, $7D, $19, $50, 80   { VBroadcastSD Ymm2,[EAx].Remap_Matrix.Value2x2 }
          Db $C4, $E2, $7D, $19, $58, 88   { VBroadcastSD Ymm3,[EAx].Remap_Matrix.Value2x3 }
          Db $C5, $FD, $59, $C4            { VMulPD Ymm0,Ymm0,Ymm4 }
          Db $C5, $F5, $59, $CD            { VMulPD Ymm1,Ymm1,Ymm5 }
          Db $C5, $ED, $59, $D6            { VMulPD Ymm2,Ymm2,Ymm6 }
          Db $C5, $E5, $59, $DF            { VMulPD Ymm3,Ymm3,Ymm7 }
          Db $C5, $FD, $58, $C1            { VAddPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $ED, $58, $D3            { VAddPD Ymm2,Ymm2,Ymm3 }
          Db $C5, $FD, $58, $C2            { VAddPD Ymm0,Ymm0,Ymm2 }
          Db $C5, $FD, $11, $47, 64        { VMovUPD [EDi].Remap_Matrix.Value2x0,Ymm0 }
          Db $C4, $E2, $7D, $19, $40, 96   { VBroadcastSD Ymm0,[EAx].Remap_Matrix.Value3x0 }
          Db $C4, $E2, $7D, $19, $48, 104  { VBroadcastSD Ymm1,[EAx].Remap_Matrix.Value3x1 }
          Db $C4, $E2, $7D, $19, $50, 112  { VBroadcastSD Ymm2,[EAx].Remap_Matrix.Value3x2 }
          Db $C4, $E2, $7D, $19, $58, 120  { VBroadcastSD Ymm3,[EAx].Remap_Matrix.Value3x3 }
          Db $C5, $FD, $59, $C4            { VMulPD Ymm0,Ymm0,Ymm4 }
          Db $C5, $F5, $59, $CD            { VMulPD Ymm1,Ymm1,Ymm5 }
          Db $C5, $ED, $59, $D6            { VMulPD Ymm2,Ymm2,Ymm6 }
          Db $C5, $E5, $59, $DF            { VMulPD Ymm3,Ymm3,Ymm7 }
          Db $C5, $FD, $58, $C1            { VAddPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $ED, $58, $D3            { VAddPD Ymm2,Ymm2,Ymm3 }
          Db $C5, $FD, $58, $C2            { VAddPD Ymm0,Ymm0,Ymm2 }
          Db $C5, $FD, $11, $47, 96        { VMovUPD [EDi].Remap_Matrix.Value3x0,Ymm0 }
         {$EndIf} {AVX}
          Pop EDi
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The FMA double precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_FMA_Double( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_FMA_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { All 4 Rows at same time, saves time & no loops too }
          Mov R9, A
          Mov R8, B
          Mov R10, My_Result
          VMovUPD Ymm0, [ R8 ].Remap_Matrix.Value0x0
          VMovUPD Ymm1, [ R8 ].Remap_Matrix.Value1x0
          VMovUPD Ymm2, [ R8 ].Remap_Matrix.Value2x0
          VMovUPD Ymm3, [ R8 ].Remap_Matrix.Value3x0
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ R9 + 0 ]
          VBroadcastSD Ymm5, [ R9 + 8 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VBroadcastSD Ymm6, [ R9 + 16 ]
          VFMAdd231PD Ymm4, Ymm5, Ymm1
          VBroadcastSD Ymm7, [ R9 + 24 ]
          VFMAdd231PD Ymm4, Ymm6, Ymm2
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm8, [ R9 + 32 ]
          VBroadcastSD Ymm9, [ R9 + 40 ]
          VMulPD Ymm8, Ymm8, Ymm0
          VBroadcastSD Ymm10, [ R9 + 48 ]
          VFMAdd231PD Ymm8, Ymm9, Ymm1
          VBroadcastSD Ymm11, [ R9 + 56 ]
          VFMAdd231PD Ymm8, Ymm10, Ymm2
          VFMAdd231PD Ymm4, Ymm7, Ymm3
          VFMAdd231PD Ymm8, Ymm11, Ymm3
          VMovUPD [ R10 ].Remap_Matrix.Value0x0, Ymm4
          VMovUPD [ R10 ].Remap_Matrix.Value1x0, Ymm8
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ R9 + 64 ]
          VBroadcastSD Ymm5, [ R9 + 72 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VBroadcastSD Ymm6, [ R9 + 80 ]
          VFMAdd231PD Ymm4, Ymm5, Ymm1
          VBroadcastSD Ymm7, [ R9 + 88 ]
          VFMAdd231PD Ymm4, Ymm6, Ymm2
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm8, [ R9 + 96 ]
          VBroadcastSD Ymm9, [ R9 + 104 ]
          VMulPD Ymm8, Ymm8, Ymm0
          VBroadcastSD Ymm10, [ R9 + 112 ]
          VFMAdd231PD Ymm8, Ymm9, Ymm1
          VBroadcastSD Ymm11, [ R9 + 120 ]
          VFMAdd231PD Ymm8, Ymm10, Ymm2
          VFMAdd231PD Ymm4, Ymm7, Ymm3
          VFMAdd231PD Ymm8, Ymm11, Ymm3
          VMovUPD [ R10 ].Remap_Matrix.Value2x0, Ymm4
          VMovUPD [ R10 ].Remap_Matrix.Value3x0, Ymm8
        End [ 'R8', 'R9', 'R10', 'Ymm0', 'Ymm1', 'Ymm2', 'Ymm3', 'Ymm4',
              'Ymm5', 'Ymm6', 'Ymm7', 'Ymm8', 'Ymm9', 'Ymm10', 'Ymm11' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push EBx
          Push EDi
         { All 4 Rows at same time, saves time & no loops too }
          Mov EAx, A
          Mov EBx, B
          Mov EDi, My_Result
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EBx ].Remap_Matrix.Value0x0
          VMovUPD Ymm1, [ EBx ].Remap_Matrix.Value1x0
          VMovUPD Ymm2, [ EBx ].Remap_Matrix.Value2x0
          VMovUPD Ymm3, [ EBx ].Remap_Matrix.Value3x0
         { My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] + A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ EAx ]
          VBroadcastSD Ymm5, [ EAx + 8 ]
          VBroadcastSD Ymm6, [ EAx + 16 ]
          VBroadcastSD Ymm7, [ EAx + 24 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VFMAdd231PD Ymm4, Ymm5, Ymm1
          VFMAdd231PD Ymm4, Ymm6, Ymm2
          VFMAdd231PD Ymm4, Ymm7, Ymm3
          VMovUPD [ EDi ].Remap_Matrix.Value0x0, Ymm4
         { My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] + A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ EAx + 32 ]
          VBroadcastSD Ymm5, [ EAx + 40 ]
          VBroadcastSD Ymm6, [ EAx + 48 ]
          VBroadcastSD Ymm7, [ EAx + 56 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VFMAdd231PD Ymm4, Ymm5, Ymm1
          VFMAdd231PD Ymm4, Ymm6, Ymm2
          VFMAdd231PD Ymm4, Ymm7, Ymm3
          VMovUPD [ EDi ].Remap_Matrix.Value1x0, Ymm4
         { My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] + A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ EAx + 64 ]
          VBroadcastSD Ymm5, [ EAx + 72 ]
          VBroadcastSD Ymm6, [ EAx + 80 ]
          VBroadcastSD Ymm7, [ EAx + 88 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VFMAdd231PD Ymm4, Ymm5, Ymm1
          VFMAdd231PD Ymm4, Ymm6, Ymm2
          VFMAdd231PD Ymm4, Ymm7, Ymm3
          VMovUPD [ EDi ].Remap_Matrix.Value2x0, Ymm4
         { My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] + A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] }
          VBroadcastSD Ymm4, [ EAx + 96 ]
          VBroadcastSD Ymm5, [ EAx + 104 ]
          VBroadcastSD Ymm6, [ EAx + 112 ]
          VBroadcastSD Ymm7, [ EAx + 120 ]
          VMulPD Ymm4, Ymm4, Ymm0
          VFMAdd231PD Ymm4, Ymm5, Ymm1
          VFMAdd231PD Ymm4, Ymm6, Ymm2
          VFMAdd231PD Ymm4, Ymm7, Ymm3
          VMovUPD [ EDi ].Remap_Matrix.Value3x0, Ymm4
         {$Else}
          Db $C5, $FD, $10, $03            { VMovUPD Ymm0,[EBx].Remap_Matrix.Value0x0 }
          Db $C5, $FD, $10, $4B, 32        { VMovUPD Ymm1,[EBx].Remap_Matrix.Value1x0 }
          Db $C5, $FD, $10, $53, 64        { VMovUPD Ymm2,[EBx].Remap_Matrix.Value2x0 }
          Db $C5, $FD, $10, $5B, 96        { VMovUPD Ymm3,[EBx].Remap_Matrix.Value3x0 }
          Db $C4, $E2, $7D, $19, $20       { VBroadcastSD Ymm4,[EAx] }
          Db $C4, $E2, $7D, $19, $68, 8    { VBroadcastSD Ymm5,[EAx+8] }
          Db $C4, $E2, $7D, $19, $70, 16   { VBroadcastSD Ymm6,[EAx+16] }
          Db $C4, $E2, $7D, $19, $78, 24   { VBroadcastSD Ymm7,[EAx+24] }
          Db $C5, $DD, $59, $E0            { VMulPD Ymm4,Ymm4,Ymm0 }
          Db $C4, $E2, $D5, $B8, $E1       { VFMAdd231PD Ymm4,Ymm5,Ymm1 }
          Db $C4, $E2, $CD, $B8, $E2       { VFMAdd231PD Ymm4,Ymm6,Ymm2 }
          Db $C4, $E2, $C5, $B8, $E3       { VFMAdd231PD Ymm4,Ymm7,Ymm3 }
          Db $C5, $FD, $11, $27            { VMovUPD [EDi].Remap_Matrix.Value0x0,Ymm4 }
          Db $C4, $E2, $7D, $19, $60, 32   { VBroadcastSD Ymm4,[EAx+32] }
          Db $C4, $E2, $7D, $19, $68, 40   { VBroadcastSD Ymm5,[EAx+40] }
          Db $C4, $E2, $7D, $19, $70, 48   { VBroadcastSD Ymm6,[EAx+48] }
          Db $C4, $E2, $7D, $19, $78, 56   { VBroadcastSD Ymm7,[EAx+56] }
          Db $C5, $DD, $59, $E0            { VMulPD Ymm4,Ymm4,Ymm0 }
          Db $C4, $E2, $D5, $B8, $E1       { VFMAdd231PD Ymm4,Ymm5,Ymm1 }
          Db $C4, $E2, $CD, $B8, $E2       { VFMAdd231PD Ymm4,Ymm6,Ymm2 }
          Db $C4, $E2, $C5, $B8, $E3       { VFMAdd231PD Ymm4,Ymm7,Ymm3 }
          Db $C5, $FD, $11, $67, 32        { VMovUPD [EDi].Remap_Matrix.Value1x0,Ymm4 }
          Db $C4, $E2, $7D, $19, $60, 64   { VBroadcastSD Ymm4,[EAx+64] }
          Db $C4, $E2, $7D, $19, $68, 72   { VBroadcastSD Ymm5,[EAx+72] }
          Db $C4, $E2, $7D, $19, $70, 80   { VBroadcastSD Ymm6,[EAx+80] }
          Db $C4, $E2, $7D, $19, $78, 88   { VBroadcastSD Ymm7,[EAx+88] }
          Db $C5, $DD, $59, $E0            { VMulPD Ymm4,Ymm4,Ymm0 }
          Db $C4, $E2, $D5, $B8, $E1       { VFMAdd231PD Ymm4,Ymm5,Ymm1 }
          Db $C4, $E2, $CD, $B8, $E2       { VFMAdd231PD Ymm4,Ymm6,Ymm2 }
          Db $C4, $E2, $C5, $B8, $E3       { VFMAdd231PD Ymm4,Ymm7,Ymm3 }
          Db $C5, $FD, $11, $67, 64        { VMovUPD [EDi].Remap_Matrix.Value2x0,Ymm4 }
          Db $C4, $E2, $7D, $19, $60, 96   { VBroadcastSD Ymm4,[EAx+96] }
          Db $C4, $E2, $7D, $19, $68, 104  { VBroadcastSD Ymm5,[EAx+104] }
          Db $C4, $E2, $7D, $19, $70, 112  { VBroadcastSD Ymm6,[EAx+112] }
          Db $C4, $E2, $7D, $19, $78, 120  { VBroadcastSD Ymm7,[EAx+120] }
          Db $C5, $DD, $59, $E0            { VMulPD Ymm4,Ymm4,Ymm0 }
          Db $C4, $E2, $D5, $B8, $E1       { VFMAdd231PD Ymm4,Ymm5,Ymm1 }
          Db $C4, $E2, $CD, $B8, $E2       { VFMAdd231PD Ymm4,Ymm6,Ymm2 }
          Db $C4, $E2, $C5, $B8, $E3       { VFMAdd231PD Ymm4,Ymm7,Ymm3 }
          Db $C5, $FD, $11, $67, 96        { VMovUPD [EDi].Remap_Matrix.Value3x0,Ymm4 }
         {$EndIf} {AVX}
          Pop EDi
          Pop EBx
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_VFP_Single( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
         (* First row *)
          FLdS S16, [ R0, Remap_Matrix.Value0x0 ]
          FLdS S17, [ R0, Remap_Matrix.Value0x1 ]
          FLdS S18, [ R0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x0 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x1 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value0x1 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x2 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x3 := 0.0 *)
          FSubS S0, S0, S0
          FStS S0, [ R2, Remap_Matrix.Value0x3 ]
         (* Second row *)
          FLdS S16, [ R0, Remap_Matrix.Value1x0 ]
          FLdS S17, [ R0, Remap_Matrix.Value1x1 ]
          FLdS S18, [ R0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x0 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x1 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value1x1 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x2 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x3 := 0.0 *)
          FSubS S0, S0, S0
          FStS S0, [ R2, Remap_Matrix.Value1x3 ]
         (* Third row *)
          FLdS S16, [ R0, Remap_Matrix.Value2x0 ]
          FLdS S17, [ R0, Remap_Matrix.Value2x1 ]
          FLdS S18, [ R0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x0 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x1 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value2x1 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x2 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FAddS S0, S8, S9
          FAddS S0, S0, S10
          FStS S0, [ R2, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x3 := 0.0 *)
          FSubS S0, S0, S0
          FStS S0, [ R2, Remap_Matrix.Value2x3 ]
         (* Forth row *)
          FLdS S16, [ R0, Remap_Matrix.Value3x0 ]
          FLdS S17, [ R0, Remap_Matrix.Value3x1 ]
          FLdS S18, [ R0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x0 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FLdS S0, [ R1, Remap_Matrix.Value3x0 ]
          FAddS S1, S8, S9
          FAddS S2, S10, S0
          FAddS S0, S1, S2
          FStS S0, [ R2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x1 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FLdS S0, [ R1, Remap_Matrix.Value3x1 ]
          FAddS S1, S8, S9
          FAddS S2, S10, S0
          FAddS S0, S1, S2
          FStS S0, [ R2, Remap_Matrix.Value3x1 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          FLdS S12, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x2 ]
          FMulS S8, S16, S12 (* Multiply vectors together *)
          FLdS S0, [ R1, Remap_Matrix.Value3x2 ]
          FAddS S1, S8, S9
          FAddS S2, S10, S0
          FAddS S0, S1, S2
          FStS S0, [ R2, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x3 := 0.0 *)
          FSubS S0, S0, S0
          FStS S0, [ R2, Remap_Matrix.Value3x3 ]
        End [ 'R0', 'R1', 'R2', 'S0', 'S1', 'S2', 'S12', 'S13', 'S14', 'S16', 'S17', 'S18'  ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_VFP_Double( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, My_Result
         (* First row *)
          FLdD D12, [ R0, Remap_Matrix.Value0x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value0x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x0 := A_Remap.Value0x0 * B_Remap.Value0x0 +
                                A_Remap.Value0x1 * B_Remap.Value1x0 +
                                A_Remap.Value0x2 * B_Remap.Value2x0 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x0 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value0x0 ]
         (* R_Remap.Value0x1 := A_Remap.Value0x0 * B_Remap.Value0x1 +
                                A_Remap.Value0x1 * B_Remap.Value1x1 +
                                A_Remap.Value0x2 * B_Remap.Value2x1 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x1 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value0x1 ]
         (* R_Remap.Value0x2 := A_Remap.Value0x0 * B_Remap.Value0x2 +
                                A_Remap.Value0x1 * B_Remap.Value1x2 +
                                A_Remap.Value0x2 * B_Remap.Value2x2 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x2 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value0x2 ]
         (* R_Remap.Value0x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value0x3 ]
         (* Second row *)
          FLdD D12, [ R0, Remap_Matrix.Value1x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value1x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x0 := A_Remap.Value1x0 * B_Remap.Value0x0 +
                                A_Remap.Value1x1 * B_Remap.Value1x0 +
                                A_Remap.Value1x2 * B_Remap.Value2x0 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x0 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value1x0 ]
         (* R_Remap.Value1x1 := A_Remap.Value1x0 * B_Remap.Value0x1 +
                                A_Remap.Value1x1 * B_Remap.Value1x1 +
                                A_Remap.Value1x2 * B_Remap.Value2x1 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x1 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value1x1 ]
         (* R_Remap.Value1x2 := A_Remap.Value1x0 * B_Remap.Value0x2 +
                                A_Remap.Value1x1 * B_Remap.Value1x2 +
                                A_Remap.Value1x2 * B_Remap.Value2x2 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x2 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value1x2 ]
         (* R_Remap.Value1x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value1x3 ]
         (* Third row *)
          FLdD D12, [ R0, Remap_Matrix.Value2x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value2x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x0 := A_Remap.Value2x0 * B_Remap.Value0x0 +
                                A_Remap.Value2x1 * B_Remap.Value1x0 +
                                A_Remap.Value2x2 * B_Remap.Value2x0 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x0 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value2x0 ]
         (* R_Remap.Value2x1 := A_Remap.Value2x0 * B_Remap.Value0x1 +
                                A_Remap.Value2x1 * B_Remap.Value1x1 +
                                A_Remap.Value2x2 * B_Remap.Value2x1 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x1 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value2x1 ]
         (* R_Remap.Value2x2 := A_Remap.Value2x0 * B_Remap.Value0x2 +
                                A_Remap.Value2x1 * B_Remap.Value1x2 +
                                A_Remap.Value2x2 * B_Remap.Value2x2 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x2 ]
          FMulD D4, D12, D8
          FAddD D0, D4, D5
          FAddD D0, D0, D6
          FStD D0, [ R2, Remap_Matrix.Value2x2 ]
         (* R_Remap.Value2x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value2x3 ]
         (* Forth row *)
          FLdD D12, [ R0, Remap_Matrix.Value3x0 ]
          FLdD D13, [ R0, Remap_Matrix.Value3x1 ]
          FLdD D14, [ R0, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x0 := A_Remap.Value3x0 * B_Remap.Value0x0 +
                                A_Remap.Value3x1 * B_Remap.Value1x0 +
                                A_Remap.Value3x2 * B_Remap.Value2x0 +
                                B_Remap.Value3x0 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x0 ]
          FMulD D4, D12, D8
          FLdD D0, [ R1, Remap_Matrix.Value3x0 ]
          FAddD D1, D4, D5
          FAddD D2, D6, D0
          FAddD D0, D1, D2
          FStD D0, [ R2, Remap_Matrix.Value3x0 ]
         (* R_Remap.Value3x1 := A_Remap.Value3x0 * B_Remap.Value0x1 +
                                A_Remap.Value3x1 * B_Remap.Value1x1 +
                                A_Remap.Value3x2 * B_Remap.Value2x1 +
                                B_Remap.Value3x1 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x1 ]
          FMulD D4, D12, D8
          FLdD D0, [ R1, Remap_Matrix.Value3x1 ]
          FAddD D1, D4, D5
          FAddD D2, D6, D0
          FAddD D0, D1, D2
          FStD D0, [ R2, Remap_Matrix.Value3x1 ]
         (* R_Remap.Value3x2 := A_Remap.Value3x0 * B_Remap.Value0x2 +
                                A_Remap.Value3x1 * B_Remap.Value1x2 +
                                A_Remap.Value3x2 * B_Remap.Value2x2 +
                                B_Remap.Value3x2 *)
          FLdD D8, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x2 ]
          FMulD D4, D12, D8
          FLdD D0, [ R1, Remap_Matrix.Value3x2 ]
          FAddD D1, D4, D5
          FAddD D2, D6, D0
          FAddD D0, D1, D2
          FStD D0, [ R2, Remap_Matrix.Value3x2 ]
         (* R_Remap.Value3x3 := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Remap_Matrix.Value3x3 ]
        End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D2', 'D8', 'D9', 'D10', 'D12', 'D13', 'D14'  ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Matrix Multiply *)
    Procedure Matrix_Multiply_Neon_Single( Var A, B, My_Result: Matrix_4x4 ); Far;
      Const
        Title = 'Matrix_Multiply_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, A
          LdR R1, B
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]!
          VLd1.32 Q1, [ R0 ]!
          VLd1.32 Q2, [ R0 ]!
          VLd1.32 Q3, [ R0 ]!
          VLd1.32 Q4, [ R1 ]!
          VLd1.32 Q5, [ R1 ]!
          VLd1.32 Q6, [ R1 ]!
          VLd1.32 Q7, [ R1 ]!
          LdR R0, My_Result
         (* My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] +
                                 A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] *)
          VMul.F32 Q8, Q4, D0[0]
          VMlA.F32 Q8, Q5, D0[1]
          VMlA.F32 Q8, Q6, D1[0]
          VMlA.F32 Q8, Q7, D1[1]
         (* My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] +
                                 A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] *)
          VMul.F32 Q9, Q4, D2[0]
          VMlA.F32 Q9, Q5, D2[1]
          VMlA.F32 Q9, Q6, D3[0]
          VMlA.F32 Q9, Q7, D3[1]
         (* My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] +
                                 A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] *)
          VMul.F32 Q10, Q4, D4[0]
          VMlA.F32 Q10, Q5, D4[1]
          VMlA.F32 Q10, Q6, D5[0]
          VMlA.F32 Q10, Q7, D5[1]
         (* My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] +
                                 A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] *)
          VMul.F32 Q11, Q4, D6[0]
          VMlA.F32 Q11, Q5, D6[1]
          VMlA.F32 Q11, Q6, D7[0]
          VMlA.F32 Q11, Q7, D7[1]
         (* Store result *)
          VSt1.32 Q8,  [ R0 ]!
          VSt1.32 Q9,  [ R0 ]!
          VSt1.32 Q10, [ R0 ]!
          VSt1.32 Q11, [ R0 ]!
         {$Else}
          .Long 0xF4200A8D  (* VLd1.32 Q0,[R0]! *)
          .Long 0xF4202A8D  (* VLd1.32 Q1,[R0]! *)
          .Long 0xF4204A8D  (* VLd1.32 Q2,[R0]! *)
          .Long 0xF4206A8D  (* VLd1.32 Q3,[R0]! *)
          .Long 0xF4218A8D  (* VLd1.32 Q4,[R1]! *)
          .Long 0xF421AA8D  (* VLd1.32 Q5,[R1]! *)
          .Long 0xF421CA8D  (* VLd1.32 Q6,[R1]! *)
          .Long 0xF421EA8D  (* VLd1.32 Q7,[R1]! *)
          LdR R0, My_Result
          .Long 0xF3E80940  (* VMul.F32 Q8,Q4,D0[0] *)
          .Long 0xF3EA0160  (* VMlA.F32 Q8,Q5,D0[1] *)
          .Long 0xF3EC0141  (* VMlA.F32 Q8,Q6,D1[0] *)
          .Long 0xF3EE0161  (* VMlA.F32 Q8,Q7,D1[1] *)
          .Long 0xF3E82942  (* VMul.F32 Q9,Q4,D2[0] *)
          .Long 0xF3EA2162  (* VMlA.F32 Q9,Q5,D2[1] *)
          .Long 0xF3EC2143  (* VMlA.F32 Q9,Q6,D3[0] *)
          .Long 0xF3EE2163  (* VMlA.F32 Q9,Q7,D3[1] *)
          .Long 0xF3E84944  (* VMul.F32 Q10,Q4,D4[0] *)
          .Long 0xF3EA4164  (* VMlA.F32 Q10,Q5,D4[1] *)
          .Long 0xF3EC4145  (* VMlA.F32 Q10,Q6,D5[0] *)
          .Long 0xF3EE4165  (* VMlA.F32 Q10,Q7,D5[1] *)
          .Long 0xF3E86946  (* VMul.F32 Q11,Q4,D6[0] *)
          .Long 0xF3EA6166  (* VMlA.F32 Q11,Q5,D6[1] *)
          .Long 0xF3EC6147  (* VMlA.F32 Q11,Q6,D7[0] *)
          .Long 0xF3EE6167  (* VMlA.F32 Q11,Q7,D7[1] *)
          .Long 0xF4400A8D  (* VSt1.32 Q8,[R0]! *)
          .Long 0xF4402A8D  (* VSt1.32 Q9,[R0]! *)
          .Long 0xF4404A8D  (* VSt1.32 Q10,[R0]! *)
          .Long 0xF4406A8D  (* VSt1.32 Q11,[R0]! *)
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7',
              'D8', 'D9', 'D10', 'D11', 'D12', 'D13', 'D14', 'D15',
              'D16', 'D17', 'D18', 'D19', 'D20', 'D21', 'D22', 'D23' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
         {$IfDef Neon}
          Ld1 { V0.4S, V1.4S, V2.4S, V3.4S }, [ X0 ]
          Ld1 { V4.4S, V5.4S, V6.4S, V7.4S }, [ X1 ]
          LdR X0, My_Result
         (* My_Result[ 0, ? ] := A[ 0, 0 ] * B[ 0, ? ] + A[ 0, 1 ] * B[ 1, ? ] +
                                 A[ 0, 2 ] * B[ 2, ? ] + A[ 0, 3 ] * B[ 3, ? ] *)
          FMul V8.4S, V4.4S, V0.S[0]
         (* My_Result[ 1, ? ] := A[ 1, 0 ] * B[ 0, ? ] + A[ 1, 1 ] * B[ 1, ? ] +
                                 A[ 1, 2 ] * B[ 2, ? ] + A[ 1, 3 ] * B[ 3, ? ] *)
          FMul V9.4S, V4.4S, V1.S[0]
         (* My_Result[ 2, ? ] := A[ 2, 0 ] * B[ 0, ? ] + A[ 2, 1 ] * B[ 1, ? ] +
                                 A[ 2, 2 ] * B[ 2, ? ] + A[ 2, 3 ] * B[ 3, ? ] *)
          FMul V10.4S, V4.4S, V2.S[0]
         (* My_Result[ 3, ? ] := A[ 3, 0 ] * B[ 0, ? ] + A[ 3, 1 ] * B[ 1, ? ] +
                                 A[ 3, 2 ] * B[ 2, ? ] + A[ 3, 3 ] * B[ 3, ? ] *)
          FMul V11.4S, V4.4S, V3.S[0]
          FMlA V8.4S, V5.4S, V0.S[1]
          FMlA V9.4S, V5.4S, V1.S[1]
          FMlA V10.4S, V5.4S, V2.S[1]
          FMlA V11.4S, V5.4S, V3.S[1]
          FMlA V8.4S, V6.4S, V0.S[2]
          FMlA V9.4S, V6.4S, V1.S[2]
          FMlA V10.4S, V6.4S, V2.S[2]
          FMlA V11.4S, V6.4S, V3.S[2]
          FMlA V8.4S, V7.4S, V0.S[3]
          FMlA V9.4S, V7.4S, V1.S[3]
          FMlA V10.4S, V7.4S, V2.S[3]
          FMlA V11.4S, V7.4S, V3.S[3]
          St1 { V8.4S, V9.4S, V10.4S, V11.4S }, [ X0 ]
         {$Else}
          .Long 0x4C402800  (* Ld1 {V0.4S,V1.4S,V2.4S,V3.4S},[X0] *)
          .Long 0x4C402824  (* Ld1 {V4.4S,V5.4S,V6.4S,V7.4S},[X1] *)
          LdR X0, My_Result
          .Long 0x4F809088  (* FMul V8.4S,V4.4S,V0.S[0] *)
          .Long 0x4F819089  (* FMul V9.4S,V4.4S,V1.S[0] *)
          .Long 0x4F82908A  (* FMul V10.4S,V4.4S,V2.S[0] *)
          .Long 0x4F83908B  (* FMul V11.4S,V4.4S,V3.S[0] *)
          .Long 0x4FA010A8  (* FMlA V8.4S,V5.4S,V0.S[1] *)
          .Long 0x4FA110A9  (* FMlA V9.4S,V5.4S,V1.S[1] *)
          .Long 0x4FA210AA  (* FMlA V10.4S,V5.4S,V2.S[1] *)
          .Long 0x4FA310AB  (* FMlA V11.4S,V5.4S,V3.S[1] *)
          .Long 0x4F8018C8  (* FMlA V8.4S,V6.4S,V0.S[2] *)
          .Long 0x4F8118C9  (* FMlA V9.4S,V6.4S,V1.S[2] *)
          .Long 0x4F8218CA  (* FMlA V10.4S,V6.4S,V2.S[2] *)
          .Long 0x4F8318CB  (* FMlA V11.4S,V6.4S,V3.S[2] *)
          .Long 0x4FA018E8  (* FMlA V8.4S,V7.4S,V0.S[3] *)
          .Long 0x4FA118E9  (* FMlA V9.4S,V7.4S,V1.S[3] *)
          .Long 0x4FA218EA  (* FMlA V10.4S,V7.4S,V2.S[3] *)
          .Long 0x4FA318EB  (* FMlA V11.4S,V7.4S,V3.S[3] *)
          .Long 0x4C002808  (* St1 {V8.4S,V9.4S,V10.4S,V11.4S},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7', 'Q8', 'Q9', 'Q10', 'Q11' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Normalize.

    As previously defined.

***************************************)

    Procedure Normalize( Var Vector: Vector_3D_Type );
      Const
        Title = 'Normalize';
      Var
        Hold,
        Temporary: Extended;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Vector_Magnitude( Vector, Hold );
{$IfDef Old}
        If Abs( 1.0 - Hold ) > Near_Zero
          then
            Begin
              If Hold <> 0.0
                then
                  Begin
                    Temporary := 1.0 / Hold;
                    Vector_Scale( Vector, Temporary, Vector );
                  End
                else
                  Vector := Default_Result;
             {$IfDef Debug}
              Vector_Magnitude( Vector, Hold );
              If Abs( 1.0 - Hold ) > Near_Zero
                then
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, Title + ': RunError( 1 )' );
                   {$EndIf}
                    RunError( 1 );
                  End;
             {$EndIf} {Debug}
            End;
{$Else}
        If Abs( Hold ) > Near_Zero
          then
            Begin
              Temporary := 1.0 / Hold;
              Vector_Scale( Vector, Temporary, Vector );
            End
          else
            Vector := Default_Result;
{$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Normalize with distance.

    As previously defined.

***************************************)

    Function Normalize_With_Distance( Var Vector: Vector_3D_Type ): My_Real_Type;
      Const
        Title = 'Normalize_With_Distance';
      Var
        Hold,
        Temporary: Extended;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Vector_Magnitude( Vector, Hold );
{$IfDef Old}
        If Abs( 1.0 - Hold ) > Near_Zero
          then
            If Hold <> 0.0
              then
                Begin
                  Temporary := 1.0 / Hold;
                  Vector_Scale( Vector, Temporary, Vector );
                End
              else
                Vector := Default_Result;
{$Else}
        If Abs( Hold ) > Near_Zero
          then
            Begin
              Temporary := 1.0 / Hold;
              Vector_Scale( Vector, Temporary, Vector );
            End
          else
            Vector := Default_Result;
{$EndIf}
       { Set the return value }
        Normalize_With_Distance := Hold;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Vector multiply.

    As previously defined.

***************************************)

   (* The normal versions of vector multiply *)
    Procedure Vector_Multiply_Normal( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 );
      Const
        Title = 'Vector_Multiply_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With My_Result do
          Begin
            X := Vector.X * Matrix[ 0, 0 ] +
                 Vector.Y * Matrix[ 1, 0 ] +
                 Vector.Z * Matrix[ 2, 0 ] +
                 Matrix[ 3, 0 ];
            Y := Vector.X * Matrix[ 0, 1 ] +
                 Vector.Y * Matrix[ 1, 1 ] +
                 Vector.Z * Matrix[ 2, 1 ] +
                 Matrix[ 3, 1 ];
            Z := Vector.X * Matrix[ 0, 2 ] +
                 Vector.Y * Matrix[ 1, 2 ] +
                 Vector.Z * Matrix[ 2, 2 ] +
                 Matrix[ 3, 2 ];
            W := 0.0;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Vector Multiply *)
    Procedure Vector_Multiply_Single( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, Vector
        Mov EDi, Matrix
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi ]
        FMulP
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi + 16 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd dword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FLd dword ptr [ EDi + 48 ]
        FAddP
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi + 4 ]
        FMulP
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi + 20 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd dword ptr [ EDi + 36 ]
        FMulP
        FAddP
        FLd dword ptr [ EDi + 52 ]
        FAddP
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FLd dword ptr [ EDi + 8 ]
        FMulP
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FLd dword ptr [ EDi + 24 ]
        FMulP
        FAddP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FLd dword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd dword ptr [ EDi + 56 ]
        FAddP
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, Vector
        Mov EDi, Matrix
        Mov EAx, My_Result
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FAdd dword ptr [ EDi ].Remap_Matrix.Value3x0
        FStP dword ptr [ EAx ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FAdd dword ptr [ EDi ].Remap_Matrix.Value3x1
        FStP dword ptr [ EAx ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMul dword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMul dword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMul dword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FAdd dword ptr [ EDi ].Remap_Matrix.Value3x2
        FStP dword ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP dword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Vector
        LEs Di, Matrix
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x0
        FAddP
        FAdd dword ptr [ Es:Di ].Remap_Matrix.Value3x0
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x1
        FAddP
        FAdd dword ptr [ Es:Di ].Remap_Matrix.Value3x1
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul dword ptr [ Es:Di ].Remap_Matrix.Value2x2
        FAddP
        FAdd dword ptr [ Es:Di ].Remap_Matrix.Value3x2
        LEs Di, My_Result
        FldZ
        FStP dword ptr [ Es:Di ].Vector_3D_Type.W
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP dword ptr [ Es:Di ].Vector_3D_Type.X
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector
          Mov RDx, Matrix
          Mov RAx, My_Result
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FMul dword ptr [ RDx ].Remap_Matrix.Value0x0
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FMul dword ptr [ RDx ].Remap_Matrix.Value1x0
          FAddP
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FMul dword ptr [ RDx ].Remap_Matrix.Value2x0
          FAddP
          FAdd dword ptr [ RDx ].Remap_Matrix.Value3x0
          FStP dword ptr [ RAx ].Vector_3D_Type.X
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FMul dword ptr [ RDx ].Remap_Matrix.Value0x1
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FMul dword ptr [ RDx ].Remap_Matrix.Value1x1
          FAddP
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FMul dword ptr [ RDx ].Remap_Matrix.Value2x1
          FAddP
          FAdd dword ptr [ RDx ].Remap_Matrix.Value3x1
          FStP dword ptr [ RAx ].Vector_3D_Type.Y
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FMul dword ptr [ RDx ].Remap_Matrix.Value0x2
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FMul dword ptr [ RDx ].Remap_Matrix.Value1x2
          FAddP
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FMul dword ptr [ RDx ].Remap_Matrix.Value2x2
          FAddP
          FAdd dword ptr [ RDx ].Remap_Matrix.Value3x2
          FStP dword ptr [ RAx ].Vector_3D_Type.Z
          FldZ
          FStP dword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RDx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)', 'St(4)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Vector
          LdR R1, Matrix
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R0, Vector_3D_Type.Y ]
          LdFS F2, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
          LdFS F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x0 ]
          LdFS F6, [ R1, Remap_Matrix.Value3x0 ]
          MuFS F7, F0, F3
          AdFS F6, F6, F7
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R0, Vector_3D_Type.X ]
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          LdFS F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x1 ]
          LdFS F6, [ R1, Remap_Matrix.Value3x1 ]
          MuFS F7, F0, F3
          AdFS F6, F6, F7
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R0, Vector_3D_Type.Y ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          LdFS F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFS F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFS F5, [ R1, Remap_Matrix.Value2x2 ]
          LdFS F6, [ R1, Remap_Matrix.Value3x2 ]
          MuFS F7, F0, F3
          AdFS F6, F6, F7
          MuFS F7, F1, F4
          AdFS F6, F6, F7
          MuFS F7, F2, F5
          AdFS F6, F6, F7
          StFS F6, [ R0, Vector_3D_Type.Z ]
         (* My_Result.W := 0.0 *)
          SuFS F7, F0, F0
          StFS F7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          LdR R1, Matrix
          LdR R2, My_Result
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdS S2, [ R0, Vector_3D_Type.Z ]
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
          FLdS S3, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x0 ]
          FLdS S6, [ R1, Remap_Matrix.Value3x0 ]
          FMAcS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Vector_3D_Type.X ]
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          FLdS S3, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x1 ]
          FLdS S6, [ R1, Remap_Matrix.Value3x1 ]
          FMAcS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Vector_3D_Type.Y ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          FLdS S3, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S4, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S5, [ R1, Remap_Matrix.Value2x2 ]
          FLdS S6, [ R1, Remap_Matrix.Value3x2 ]
          FMAcS S6, S0, S3
          FMAcS S6, S1, S4
          FMAcS S6, S2, S5
          FStS S6, [ R2, Vector_3D_Type.Z ]
         (* My_Result.W := 0.0 *)
          FSubS S0, S0, S0
          FStS S0, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Matrix[ 0, 0 ] +
                 Vector.Y * Matrix[ 1, 0 ] +
                 Vector.Z * Matrix[ 2, 0 ] +
                 Matrix[ 3, 0 ];
            Y := Vector.X * Matrix[ 0, 1 ] +
                 Vector.Y * Matrix[ 1, 1 ] +
                 Vector.Z * Matrix[ 2, 1 ] +
                 Matrix[ 3, 1 ];
            Z := Vector.X * Matrix[ 0, 2 ] +
                 Vector.Y * Matrix[ 1, 2 ] +
                 Vector.Z * Matrix[ 2, 2 ] +
                 Matrix[ 3, 2 ];
            W := 0.0;
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Matrix
          LdR X2, My_Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdR S2, [ X0, Vector_3D_Type.Z ]
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          LdP S3, S4, [ X1, Remap_Matrix.Value0x0 ]
          LdP S5, S6, [ X1, Remap_Matrix.Value1x0 ]
          LdP S7, S8, [ X1, Remap_Matrix.Value2x0 ]
          LdP S9, S10, [ X1, Remap_Matrix.Value3x0 ]
          FMAdd S9, S0, S3, S9
          FMAdd S10, S0, S4, S10
          FMAdd S9, S1, S5, S9
          FMAdd S10, S1, S6, S10
          FMAdd S9, S2, S7, S9
          FMAdd S10, S2, S8, S10
          StP S9, S10, [ X2, Vector_3D_Type.X ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          LdR S3, [ X1, Remap_Matrix.Value0x2 ]
          LdR S4, [ X1, Remap_Matrix.Value1x2 ]
          LdR S5, [ X1, Remap_Matrix.Value2x2 ]
          LdR S6, [ X1, Remap_Matrix.Value3x2 ]
          FMAdd S6, S0, S3, S6
          FMAdd S6, S1, S4, S6
          FMAdd S6, S2, S5, S6
         (* My_Result.W := 0.0 *)
          FSub S7, S7, S7
          StP S6, S7, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7', 'S8', 'S9', 'S10' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Matrix[ 0, 0 ] +
                 Vector.Y * Matrix[ 1, 0 ] +
                 Vector.Z * Matrix[ 2, 0 ] +
                 Matrix[ 3, 0 ];
            Y := Vector.X * Matrix[ 0, 1 ] +
                 Vector.Y * Matrix[ 1, 1 ] +
                 Vector.Z * Matrix[ 2, 1 ] +
                 Matrix[ 3, 1 ];
            Z := Vector.X * Matrix[ 0, 2 ] +
                 Vector.Y * Matrix[ 1, 2 ] +
                 Vector.Z * Matrix[ 2, 2 ] +
                 Matrix[ 3, 2 ];
            W := 0.0;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version of Vector Multiply *)
    Procedure Vector_Multiply_Double( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, Vector
        Mov EDi, Matrix
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi ]
        FMulP
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi + 32 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd qword ptr [ EDi + 64 ]
        FMulP
        FAddP
        FLd qword ptr [ EDi + 96 ]
        FAddP
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi + 8 ]
        FMulP
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd qword ptr [ EDi + 72 ]
        FMulP
        FAddP
        FLd qword ptr [ EDi + 104 ]
        FAddP
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FLd qword ptr [ EDi + 16 ]
        FMulP
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FLd qword ptr [ EDi + 48 ]
        FMulP
        FAddP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FLd qword ptr [ EDi + 80 ]
        FMulP
        FAddP
        FLd qword ptr [ EDi + 112 ]
        FAddP
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FSTP qword ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, Vector
        Mov EDi, Matrix
        Mov EAx, My_Result
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x0
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x0
        FAddP
        FAdd qword ptr [ EDi ].Remap_Matrix.Value3x0
        FStP qword ptr [ EAx ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x1
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x1
        FAddP
        FAdd qword ptr [ EDi ].Remap_Matrix.Value3x1
        FStP qword ptr [ EAx ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FMul qword ptr [ EDi ].Remap_Matrix.Value0x2
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FMul qword ptr [ EDi ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FMul qword ptr [ EDi ].Remap_Matrix.Value2x2
        FAddP
        FAdd qword ptr [ EDi ].Remap_Matrix.Value3x2
        FStP qword ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP qword ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Vector
        LEs Di, Matrix
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x0
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x0
        FAddP
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x0
        FAddP
        FAdd qword ptr [ Es:Di ].Remap_Matrix.Value3x0
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x1
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x1
        FAddP
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x1
        FAddP
        FAdd qword ptr [ Es:Di ].Remap_Matrix.Value3x1
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value0x2
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value1x2
        FAddP
        FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FMul qword ptr [ Es:Di ].Remap_Matrix.Value2x2
        FAddP
        FAdd qword ptr [ Es:Di ].Remap_Matrix.Value3x2
        LEs Di, My_Result
        FldZ
        FSTP qword ptr [ Es:Di ].Vector_3D_Type.W
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
        FStP qword ptr [ Es:Di ].Vector_3D_Type.X
        Pop Ds
        FWait
      End;
     {$Else}
      Const
        Title = 'Vector_Multiply_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector
          Mov RDx, Matrix
          Mov RAx, My_Result
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FMul qword ptr [ RDx ].Remap_Matrix.Value0x0
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FMul qword ptr [ RDx ].Remap_Matrix.Value1x0
          FAddP
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FMul qword ptr [ RDx ].Remap_Matrix.Value2x0
          FAddP
          FAdd qword ptr [ RDx ].Remap_Matrix.Value3x0
          FStP qword ptr [ RAx ].Vector_3D_Type.X
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FMul qword ptr [ RDx ].Remap_Matrix.Value0x1
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FMul qword ptr [ RDx ].Remap_Matrix.Value1x1
          FAddP
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FMul qword ptr [ RDx ].Remap_Matrix.Value2x1
          FAddP
          FAdd qword ptr [ RDx ].Remap_Matrix.Value3x1
          FStP qword ptr [ RAx ].Vector_3D_Type.Y
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FMul qword ptr [ RDx ].Remap_Matrix.Value0x2
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FMul qword ptr [ RDx ].Remap_Matrix.Value1x2
          FAddP
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FMul qword ptr [ RDx ].Remap_Matrix.Value2x2
          FAddP
          FAdd qword ptr [ RDx ].Remap_Matrix.Value3x2
          FStP qword ptr [ RAx ].Vector_3D_Type.Z
          FldZ
          FStP qword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RDx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Vector
          LdR R1, Matrix
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R0, Vector_3D_Type.Y ]
          LdFD F2, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
          LdFD F3, [ R1, Remap_Matrix.Value0x0 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x0 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x0 ]
          LdFD F6, [ R1, Remap_Matrix.Value3x0 ]
          MuFD F7, F0, F3
          AdFD F6, F6, F7
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R0, Vector_3D_Type.X ]
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          LdFD F3, [ R1, Remap_Matrix.Value0x1 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x1 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x1 ]
          LdFD F6, [ R1, Remap_Matrix.Value3x1 ]
          MuFD F7, F0, F3
          AdFD F6, F6, F7
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R0, Vector_3D_Type.Y ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          LdFD F3, [ R1, Remap_Matrix.Value0x2 ]
          LdFD F4, [ R1, Remap_Matrix.Value1x2 ]
          LdFD F5, [ R1, Remap_Matrix.Value2x2 ]
          LdFD F6, [ R1, Remap_Matrix.Value3x2 ]
          MuFD F7, F0, F3
          AdFD F6, F6, F7
          MuFD F7, F1, F4
          AdFD F6, F6, F7
          MuFD F7, F2, F5
          AdFD F6, F6, F7
          StFD F6, [ R0, Vector_3D_Type.Z ]
         (* My_Result.W := 0.0 *)
          SuFD F7, F0, F0
          StFD F7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          LdR R1, Matrix
          LdR R2, My_Result
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
          FLdD D3, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D4, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D5, [ R1, Remap_Matrix.Value2x0 ]
          FLdD D6, [ R1, Remap_Matrix.Value3x0 ]
          FMAcD D6, D0, D3
          FMAcD D6, D1, D4
          FMAcD D6, D2, D5
          FStD D6, [ R2, Vector_3D_Type.X ]
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          FLdD D3, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D4, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D5, [ R1, Remap_Matrix.Value2x1 ]
          FLdD D6, [ R1, Remap_Matrix.Value3x1 ]
          FMAcD D6, D0, D3
          FMAcD D6, D1, D4
          FMAcD D6, D2, D5
          FStD D6, [ R2, Vector_3D_Type.Y ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          FLdD D3, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D4, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D5, [ R1, Remap_Matrix.Value2x2 ]
          FLdD D6, [ R1, Remap_Matrix.Value3x2 ]
          FMAcD D6, D0, D3
          FMAcD D6, D1, D4
          FMAcD D6, D2, D5
          FStD D6, [ R2, Vector_3D_Type.Z ]
         (* My_Result.W := 0.0 *)
          FSubD D0, D0, D0
          FStD D0, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Matrix
          LdR X2, My_Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdR D2, [ X0, Vector_3D_Type.Z ]
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          LdP D3, D4, [ X1, Remap_Matrix.Value0x0 ]
          LdP D5, D6, [ X1, Remap_Matrix.Value1x0 ]
          LdP D7, D8, [ X1, Remap_Matrix.Value2x0 ]
          LdP D9, D10, [ X1, Remap_Matrix.Value3x0 ]
          FMAdd D9, D0, D3, D9
          FMAdd D10, D0, D4, D10
          FMAdd D9, D1, D5, D9
          FMAdd D10, D1, D6, D10
          FMAdd D9, D2, D7, D9
          FMAdd D10, D2, D8, D10
          StP D9, D10, [ X2, Vector_3D_Type.X ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          LdR D3, [ X1, Remap_Matrix.Value0x2 ]
          LdR D4, [ X1, Remap_Matrix.Value1x2 ]
          LdR D5, [ X1, Remap_Matrix.Value2x2 ]
          LdR D6, [ X1, Remap_Matrix.Value3x2 ]
          FMAdd D6, D0, D3, D6
          FMAdd D6, D1, D4, D6
          FMAdd D6, D2, D5, D6
         (* My_Result.W := 0.0 *)
          FSub D7, D7, D7
          StP D6, D7, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Matrix[ 0, 0 ] +
                 Vector.Y * Matrix[ 1, 0 ] +
                 Vector.Z * Matrix[ 2, 0 ] +
                 Matrix[ 3, 0 ];
            Y := Vector.X * Matrix[ 0, 1 ] +
                 Vector.Y * Matrix[ 1, 1 ] +
                 Vector.Z * Matrix[ 2, 1 ] +
                 Matrix[ 3, 1 ];
            Z := Vector.X * Matrix[ 0, 2 ] +
                 Vector.Y * Matrix[ 1, 2 ] +
                 Vector.Z * Matrix[ 2, 2 ] +
                 Matrix[ 3, 2 ];
            W := 0.0;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Vector Multiply *)
    Procedure Vector_Multiply_Extended( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov ESi, Vector
        Mov EDi, Matrix
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ]
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi + 40 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi + 80 ]
        FMulP
        FAddP
        FLd tbyte ptr [ EDi + 120 ]
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi + 10 ]
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi + 50 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi + 90 ]
        FMulP
        FAddP
        FLd tbyte ptr [ EDi + 130 ]
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi + 20 ]
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi + 60 ]
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi + 100 ]
        FMulP
        FAddP
        FLd tbyte ptr [ EDi + 140 ]
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EAx
        Push ESi
        Push EDi
        Mov ESi, Vector
        Mov EDi, Matrix
        Mov EAx, My_Result
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x0
        FMulP
        FAddP
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value3x0
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x1
        FMulP
        FAddP
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value3x1
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value2x2
        FMulP
        FAddP
        FLd tbyte ptr [ EDi ].Remap_Matrix.Value3x2
        FAddP
        FStP tbyte ptr [ EAx ].Vector_3D_Type.Z
        FldZ
        FStP tbyte ptr [ EAx ].Vector_3D_Type.W
        Pop EDi
        Pop ESi
        Pop EAx
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Vector
        LEs Di, Matrix
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x0
        FMulP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x0
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x0
        FMulP
        FAddP
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value3x0
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x1
        FMulP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x1
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x1
        FMulP
        FAddP
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value3x1
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value0x2
        FMulP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value1x2
        FMulP
        FAddP
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value2x2
        FMulP
        FAddP
        FLd tbyte ptr [ Es:Di ].Remap_Matrix.Value3x2
        FAddP
        LEs Di, My_Result
        FldZ
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector
          Mov RDx, Matrix
          Mov RAx, My_Result
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value0x0
          FMulP
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value1x0
          FMulP
          FAddP
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value2x0
          FMulP
          FAddP
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value3x0
          FAddP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value0x1
          FMulP
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value1x1
          FMulP
          FAddP
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value2x1
          FMulP
          FAddP
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value3x1
          FAddP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value0x2
          FMulP
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value1x2
          FMulP
          FAddP
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value2x2
          FMulP
          FAddP
          FLd tbyte ptr [ RDx ].Remap_Matrix.Value3x2
          FAddP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Z
          FldZ
          FStP tbyte ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RDx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Matrix[ 0, 0 ] +
                 Vector.Y * Matrix[ 1, 0 ] +
                 Vector.Z * Matrix[ 2, 0 ] +
                 Matrix[ 3, 0 ];
            Y := Vector.X * Matrix[ 0, 1 ] +
                 Vector.Y * Matrix[ 1, 1 ] +
                 Vector.Z * Matrix[ 2, 1 ] +
                 Matrix[ 3, 1 ];
            Z := Vector.X * Matrix[ 0, 2 ] +
                 Vector.Y * Matrix[ 1, 2 ] +
                 Vector.Z * Matrix[ 2, 2 ] +
                 Matrix[ 3, 2 ];
            W := 0.0;
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version of Vector Multiply *)
    Procedure Vector_Multiply_3DNow_Single( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
     {$IfDef AMD64}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_3DNow_Single starting' );
       {$EndIf}
        Asm
          Mov RAx, Vector
          MovD MM0, dword ptr [ RAx ].Vector_3D_Type.X
          MovD MM2, dword ptr [ RAx ].Vector_3D_Type.Y
          PUnPckHDQ MM0, MM0
          MovD MM4, dword ptr [ RAx ].Vector_3D_Type.Z
          Mov RAx, Matrix
          PUnPckHDQ MM2, MM2
          MovQ MM1, MM0
          MovQ MM3, MM2
          PUnPckHDQ MM4, MM4
          PFMul MM0, [ RAx ]
          MovQ MM5, MM4
          PFMul MM1, [ RAx ].Remap_Matrix.Value0x2
          PFAdd MM0, [ RAx ].Remap_Matrix.Value3x0
          PFMul MM2, [ RAx ].Remap_Matrix.Value1x0
          PFAdd MM1, [ RAx ].Remap_Matrix.Value3x2
          PFMul MM3, [ RAx ].Remap_Matrix.Value1x2
          PFAdd MM0, MM2
          PFMul MM4, [ RAx].Remap_Matrix.Value2x0
          PFAdd MM1, MM3
          PFMul MM5, [ RAx ].Remap_Matrix.Value2x2
          Mov RAx, My_Result
          PFAdd MM0, MM4
          PFAdd MM1, MM5
          MovQ [ RAx ], MM0
          MovQ [ RAx ].Vector_3D_Type.Z, MM1
          FEMMS
        End [ 'RAx', 'MM0', 'MM1', 'MM2', 'MM3', 'MM4', 'MM5' ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_3DNow_Single finished' );
       {$EndIf}
      End;
     {$Else}
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Vector
        Mov EDi, Matrix
        Mov EAx, My_Result
        Db $0F, $6E, $06            { MovD MM0,[ESi] }
        Db $0F, $6E, $56, $04       { MovD MM2,[ESi].Vector_3D_Type.Y }
        Db $0F, $62, $C0            { PUnPckHDQ MM0,MM0 }
        Db $0F, $6E, $66, $08       { MovD MM4,[ESi].Vector_3D_Type.Z }
        Db $0F, $62, $D2            { PUnPckHDQ MM2,MM2 }
        Db $0F, $7F, $C1            { MovQ MM1,MM0 }
        Db $0F, $7F, $D3            { MovQ MM3,MM2 }
        Db $0F, $62, $E4            { PUnPckHDQ MM4,MM4 }
        Db $0F, $0F, $07, $B4       { PFMul MM0,[EDi] }
        Db $0F, $7F, $E5            { MovQ MM5,MM4 }
        Db $0F, $0F, $4F, $08, $B4  { PFMul MM1,[EDi+8] }
        Db $0F, $0F, $47, $30, $9E  { PFAdd MM0,[EDi+48] }
        Db $0F, $0F, $57, $10, $B4  { PFMul MM2,[EDi+16] }
        Db $0F, $0F, $4F, $38, $9E  { PFAdd MM1,[EDi+56] }
        Db $0F, $0F, $5F, $18, $B4  { PFMul MM3,[EDi+24] }
        Db $0F, $0F, $C2, $9E       { PFAdd MM0,MM2 }
        Db $0F, $0F, $67, $20, $B4  { PFMul MM4,[EDi+32] }
        Db $0F, $0F, $CB, $9E       { PFAdd MM1,MM3 }
        Db $0F, $0F, $6F, $28, $B4  { PFMul MM5,[EDi+40] }
        Db $0F, $0F, $C4, $9E       { PFAdd MM0,MM4 }
        Db $0F, $0F, $CD, $9E       { PFAdd MM1,MM5 }
        Db $0F, $7F, $00            { MovQ [EAx],MM0 }
        Db $0F, $7F, $48, $08       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
        Dw $0E0F
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push EAx
          Push ESi
          Push EDi
          Mov ESi, Vector
          Mov EDi, Matrix
          Mov EAx, My_Result
          Db $0F, $6E, $06            { MovD MM0,[ESi] }
          Db $0F, $6E, $56, $04       { MovD MM2,[ESi].Vector_3D_Type.Y }
          Db $0F, $62, $C0            { PUnPckHDQ MM0,MM0 }
          Db $0F, $6E, $66, $08       { MovD MM4,[ESi].Vector_3D_Type.Z }
          Db $0F, $62, $D2            { PUnPckHDQ MM2,MM2 }
          Db $0F, $7F, $C1            { MovQ MM1,MM0 }
          Db $0F, $7F, $D3            { MovQ MM3,MM2 }
          Db $0F, $62, $E4            { PUnPckHDQ MM4,MM4 }
          Db $0F, $0F, $07, $B4       { PFMul MM0,[EDi] }
          Db $0F, $7F, $E5            { MovQ MM5,MM4 }
          Db $0F, $0F, $4F, $08, $B4  { PFMul MM1,[EDi+8] }
          Db $0F, $0F, $47, $30, $9E  { PFAdd MM0,[EDi+48] }
          Db $0F, $0F, $57, $10, $B4  { PFMul MM2,[EDi+16] }
          Db $0F, $0F, $4F, $38, $9E  { PFAdd MM1,[EDi+56] }
          Db $0F, $0F, $5F, $18, $B4  { PFMul MM3,[EDi+24] }
          Db $0F, $0F, $C2, $9E       { PFAdd MM0,MM2 }
          Db $0F, $0F, $67, $20, $B4  { PFMul MM4,[EDi+32] }
          Db $0F, $0F, $CB, $9E       { PFAdd MM1,MM3 }
          Db $0F, $0F, $6F, $28, $B4  { PFMul MM5,[EDi+40] }
          Db $0F, $0F, $C4, $9E       { PFAdd MM0,MM4 }
          Db $0F, $0F, $CD, $9E       { PFAdd MM1,MM5 }
          Db $0F, $7F, $00            { MovQ [EAx],MM0 }
          Db $0F, $7F, $48, $08       { MovQ [EAx].Vector_3D_Type.Z,MM1 }
          Dw FEMMS
          Pop EDi
          Pop ESi
          Pop EAx
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_3DNow_Single starting' );
       {$EndIf}
       { This should never get called }
        RunError( Invalid_Function );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Multiply_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

   (* The SSE single precision version of Vector Multiply *)  {SSE=2}
    Procedure Vector_Multiply_SSE_Single( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { My_Result := Vector.X * Matrix[ 0, ? ] + Vector.Y * Matrix[ 1, ? ] + Vector.Z * Matrix[ 2, ? ] + Matrix[ 3, ? ] }
          Mov RSi, Vector
          Mov RAx, Matrix
          MovSS Xmm0, [ RSi ].Vector_3D_Type.X
          ShufPS Xmm0, Xmm0, 0
          MovUPS Xmm1, [ RAx ].Remap_Matrix.Value0x0
          MulPS Xmm0, Xmm1
          MovSS Xmm1, [ RSi ].Vector_3D_Type.Y
          ShufPS Xmm1, Xmm1, 0
          MovUPS Xmm2, [ RAx ].Remap_Matrix.Value1x0
          MulPS Xmm1, Xmm2
          AddPS Xmm0, Xmm1
          MovSS Xmm1, [ RSi ].Vector_3D_Type.Z
          ShufPS Xmm1, Xmm1, 0
          MovUPS Xmm2, [ RAx ].Remap_Matrix.Value2x0
          MulPS Xmm1, Xmm2
          AddPS Xmm0, Xmm1
          MovUPS Xmm2, [ RAx ].Remap_Matrix.Value3x0
          Mov RAx, My_Result
          AddPS Xmm0, Xmm2
          MovUPS [ RAx ].Vector_3D_Type.X, Xmm0
          XOrPS Xmm1, Xmm1
          MovSS [ RAx ].Vector_3D_Type.W, Xmm1
        End [ 'RAx', 'RSi', 'Xmm0', 'Xmm1', 'Xmm2' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push ESi
         { My_Result := Vector.X * Matrix[ 0, ? ] + Vector.Y * Matrix[ 1, ? ] + Vector.Z * Matrix[ 2, ? ] + Matrix[ 3, ? ] }
          Mov ESi, Vector
          Mov EAx, Matrix
         {$IfDef KnowSSE}
          MovSS Xmm0, [ ESi ].Vector_3D_Type.X
          ShufPS Xmm0, Xmm0, 0
          MovUPS Xmm1, [ EAx ].Remap_Matrix.Value0x0
          MulPS Xmm0, Xmm1
          MovSS Xmm1, [ ESi ].Vector_3D_Type.Y
          ShufPS Xmm1, Xmm1, 0
          MovUPS Xmm2, [ EAx ].RemapMatrix.Value1x0
          MulPS Xmm1, Xmm2
          AddPS Xmm0, Xmm1
          MovSS Xmm1, [ ESi ].Vector_3D_Type.Z
          ShufPS Xmm1, Xmm1, 0
          MovUPS Xmm2, [ EAx ].Remap_Matrix.Value2x0
          MulPS Xmm1, Xmm2
          AddPS Xmm0, Xmm1
          MovUPS Xmm2, [ EAx ].Remap_Matrix.Value3x0
          Mov EAx, My_Result
          AddPS Xmm0, Xmm2
          MovUPS [ EAx ].Vector_3D_Type.X, Xmm0
         {$Else}
          Db $F3, $0F, $10, $06     { MovSS Xmm0,[ESi] }
          Db $0F, $C6, $C0, 0       { ShufPS Xmm0,Xmm0,0 }
          Db $0F, $10, $08          { MovUPS Xmm1,[EAx] }
          Db $0F, $59, $C1          { MulPS Xmm0,Xmm1 }
          Db $F3, $0F, $10, $4E, 4  { MovSS Xmm1,[ESi].Vector_3D_Type.Y }
          Db $0F, $C6, $C9, 0       { ShufPS Xmm1,Xmm1,0 }
          Db $0F, $10, $50, 16      { MovUPS Xmm2,[EAx+16] }
          Db $0F, $59, $CA          { MulPS Xmm1,Xmm2 }
          Db $0F, $58, $C1          { AddPS Xmm0,Xmm1 }
          Db $F3, $0F, $10, $4E, 8  { MovSS Xmm1,[ESi].Vector_3D_Type.Z }
          Db $0F, $C6, $C9, 0       { ShufPS Xmm1,Xmm1,0 }
          Db $0F, $10, $50, 32      { MovUPS Xmm2,[EAx+32] }
          Db $0F, $59, $CA          { MulPS Xmm1,Xmm2 }
          Db $0F, $58, $C1          { AddPS Xmm0,Xmm1 }
          Db $0F, $10, $50, 48      { MovUPS Xmm2,[EAx+48] }
          Mov EAx, My_Result
          Db $0F, $58, $C2          { AddPS Xmm0,Xmm2 }
          Db $0F, $11, $00          { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          Pop ESi
          Pop EAx
        End;
        My_Result.W := 0.0;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Vector Multiply *)  {SSE=3}
    Procedure Vector_Multiply_SSE_Double( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { My_Result := Vector.X * Matrix[ 0, ? ] + Vector.Y * Matrix[ 1, ? ] + Vector.Z * Matrix[ 2, ? ] + Matrix[ 3, ? ] }
          Mov RSi, Vector
          Mov RAx, Matrix
          MovDDup Xmm0, [ RSi ].Vector_3D_Type.X
          MovUPD Xmm1, [ RAx ].Remap_Matrix.Value0x0
          MovUPD Xmm2, [ RAx ].Remap_Matrix.Value0x2
          MulPD Xmm1, Xmm0
          MulPD Xmm2, Xmm0
          MovDDup Xmm0, [ RSi ].Vector_3D_Type.Y
          MovUPD Xmm3, [ RAx ].Remap_Matrix.Value1x0
          MovUPD Xmm4, [ RAx ].Remap_Matrix.Value1x2
          MulPD Xmm3, Xmm0
          MulPD Xmm4, Xmm0
          AddPD Xmm1, Xmm3
          AddPD Xmm2, Xmm4
          MovDDup Xmm0, [ RSi ].Vector_3D_Type.Z
          MovUPD Xmm3, [ RAx ].Remap_Matrix.Value2x0
          MovUPD Xmm4, [ RAx ].Remap_Matrix.Value2x2
          MulPD Xmm3, Xmm0
          MulPD Xmm4, Xmm0
          AddPD Xmm1, Xmm3
          AddPD Xmm2, Xmm4
          MovUPD Xmm3, [ RAx ].Remap_Matrix.Value3x0
          MovUPD Xmm4, [ RAx ].Remap_Matrix.Value3x2
          Mov RAx, My_Result
          AddPD Xmm1, Xmm3
          AddPD Xmm2, Xmm4
          MovUPD [ RAx ].Vector_3D_Type.X, Xmm1
          MovUPD [ RAx ].Vector_3D_Type.Z, Xmm2
        End [ 'RAx', 'RSi', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push ESi
         { My_Result := Vector.X * Matrix[ 0, ? ] + Vector.Y * Matrix[ 1, ? ] + Vector.Z * Matrix[ 2, ? ] + Matrix[ 3, ? ] }
          Mov EAx, Matrix
          Mov ESi, Vector
         {$IfDef KnowSSE}
          MovDDup Xmm0, [ ESi ].Vector_3D_Type.X
          MovUPD Xmm1, [ EAx ].Remap_Matrix.Value0x0
          MovUPD Xmm2, [ EAx ].Remap_Matrix.Value0x2
          MulPD Xmm1, Xmm0
          MulPD Xmm2, Xmm0
          MovDDup Xmm0, [ ESi ].Vector_3D_Type.Y
          MovUPD Xmm3, [ EAx ].Remap_Matrix.Value1x0
          MovUPD Xmm4, [ EAx ].Remap_Matrix.Value1x2
          MulPD Xmm3, Xmm0
          MulPD Xmm4, Xmm0
          AddPD Xmm1, Xmm3
          AddPD Xmm2, Xmm4
          MovDDup Xmm0, [ ESi ].Vector_3D_Type.Z
          MovUPD Xmm3, [ EAx ].Remap_Matrix.Value2x0
          MovUPD Xmm4, [ EAx ].Remap_Matrix.Value2x2
          MulPD Xmm3, Xmm0
          MulPD Xmm4, Xmm0
          AddPD Xmm1, Xmm3
          AddPD Xmm2, Xmm4
          MovUPD Xmm3, [ EAx ].Remap_Matrix.Value3x0
          MovUPD Xmm4, [ EAx ].Remap_Matrix.Value3x2
          Mov EAx, My_Result
          AddPD Xmm1, Xmm3
          AddPD Xmm2, Xmm4
          MovUPD [ EAx ].Vector_3D_Type.X, Xmm1
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm2
         {$Else}
          Db $F2, $0F, $12, $06       { MovDDup Xmm0,[ESi] }
          Db $66, $0F, $10, $08       { MovUPD Xmm1,[EAx] }
          Db $66, $0F, $10, $50, 16   { MovUPD Xmm2,[EAx+16] }
          Db $66, $0F, $59, $C8       { MulPD Xmm1,Xmm0 }
          Db $66, $0F, $59, $D0       { MulPD Xmm2,Xmm0 }
          Db $F2, $0F, $12, $46, 8    { MovDDup Xmm0,[ESi].Vector_3D_Type.Y }
          Db $66, $0F, $10, $58, 32   { MovUPD Xmm3,[EAx+32] }
          Db $66, $0F, $10, $60, 48   { MovUPD Xmm4,[EAx+48] }
          Db $66, $0F, $59, $D8       { MulPD Xmm3,Xmm0 }
          Db $66, $0F, $59, $E0       { MulPD Xmm4,Xmm0 }
          Db $66, $0F, $58, $CB       { AddPD Xmm1,Xmm3 }
          Db $66, $0F, $58, $D4       { AddPD Xmm2,Xmm4 }
          Db $F2, $0F, $12, $46, 16   { MovDDup Xmm0,[ESi].Vector_3D_Type.Z }
          Db $66, $0F, $10, $58, 64   { MovUPD Xmm3,[EAx+64] }
          Db $66, $0F, $10, $60, 80   { MovUPD Xmm4,[EAx+80] }
          Db $66, $0F, $59, $D8       { MulPD Xmm3,Xmm0 }
          Db $66, $0F, $59, $E0       { MulPD Xmm4,Xmm0 }
          Db $66, $0F, $58, $CB       { AddPD Xmm1,Xmm3 }
          Db $66, $0F, $58, $D4       { AddPD Xmm2,Xmm4 }
          Db $66, $0F, $10, $58, 96   { MovUPD Xmm3,[EAx+96] }
          Db $66, $0F, $10, $60, 112  { MovUPD Xmm4,[EAx+112] }
          Mov EAx, My_Result
          Db $66, $0F, $58, $CB       { AddPD Xmm1,Xmm3 }
          Db $66, $0F, $58, $CB       { AddPD Xmm2,Xmm4 }
          Db $66, $0F, $11, $08       { MovUPD [EAx],Xmm1 }
          Db $66, $0F, $11, $50, 16   { MovUPD [EAx].Vector_3D_Type.Z,Xmm2 }
         {$EndIf} {SSE}
          Pop ESi
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The FMA single precision version of Vector Multiply *) { FMA = 1 }
    Procedure Vector_Multiply_FMA_Single( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_FMA_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{revised}
       {$IfDef AMD64}
        Asm
          Mov R8, Vector
          Mov RAx, Matrix
          VBroadCastSS Xmm0, dword ptr [ R8 ].Vector_3D_Type.X
          VBroadCastSS Xmm1, dword ptr [ R8 ].Vector_3D_Type.Y
          MovUPS Xmm2, [ RAx ].Remap_Matrix.Value0x0
          MovUPS Xmm3, [ RAx ].Remap_Matrix.Value1x0
          MulPS Xmm0, Xmm2
          MovUPS Xmm4, [ RAx ].Remap_Matrix.Value2x0
          VFMAdd231PS Xmm0, Xmm1, Xmm3
          VBroadCastSS Xmm5, dword ptr [ R8 ].Vector_3D_Type.Z
          MovUPS Xmm3, [ RAx ].Remap_Matrix.Value3x0
          VFMAdd231PS Xmm0, Xmm5, Xmm4
          Mov RAx, My_Result
          AddPS Xmm0, Xmm3
          XOrPS Xmm1, Xmm1
          BlendPS Xmm0, Xmm1, 8
          MovUPS [ RAx ].Vector_3D_Type.X, Xmm0
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4', 'Xmm5' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Matrix
         {$IfDef KnowAVX}
          MovUPS Xmm0, [ EAx ].Remap_Matrix.Value0x0
          MovUPS Xmm1, [ EAx ].Remap_Matrix.Value1x0
          MovUPS Xmm2, [ EAx ].Remap_Matrix.Value2x0
          MovUPS Xmm3, [ EAx ].Remap_Matrix.Value3x0
          Mov EAx, Vector
          VBroadCastSS Xmm4, [ EAx ].Vector_3D_Type.X
          VBroadCastSS Xmm5, [ EAx ].Vector_3D_Type.Y
          VBroadCastSS Xmm6, [ EAx ].Vector_3D_Type.Z
          VFMAdd231PS Xmm3, Xmm0, Xmm4
          Mov EAx, My_Result
          VFMAdd231PS Xmm3, Xmm1, Xmm5
          XOrPS Xmm7, Xmm7
          VFMAdd231PS Xmm3, Xmm2, Xmm6
          BlendPS Xmm3, Xmm7, 8
          MovUPS [ EAx ], Xmm3
         {$Else}
          Db $0F, $10, $00               { MovUPS Xmm0,[EAx].Remap_Matrix.Value0x0 }
          Db $0F, $10, $48, 16           { MovUPS Xmm1,[EAx].Remap_Matrix.Value1x0 }
          Db $0F, $10, $50, 32           { MovUPS Xmm2,[EAx].Remap_Matrix.Value2x0 }
          Db $0F, $10, $58, 48           { MovUPS Xmm3,[EAx].Remap_Matrix.Value3x0 }
          Mov EAx, Vector
          Db $C4, $E2, $79, $18, $20     { VBroadCastSS Xmm4,[EAx].Vector_3D_Type.X }
          Db $C4, $E2, $79, $18, $68, 4  { VBroadCastSS Xmm5,[EAx].Vector_3D_Type.Y }
          Db $C4, $E2, $79, $18, $70, 8  { VBroadCastSS Xmm6,[EAx].Vector_3D_Type.Z }
          Db $C4, $E2, $79, $B8, $DC     { VFMAdd231PS Xmm3,Xmm0,Xmm4 }
          Mov EAx, My_Result
          Db $C4, $E2, $71, $B8, $DD     { VFMAdd231PS Xmm3,Xmm1,Xmm5 }
          Db $0F, $57, $FF               { XOrPS Xmm7, Xmm7 }
          Db $C4, $E2, $69, $B8, $DE     { VFMAdd231PS Xmm3,Xmm2,Xmm6 }
          Db $66, $0F, $3A, $0C, $DF, 8  { BlendPS Xmm3,Xmm7,8 }
          Db $0F, $11, $18               { MovUPS [EAx],Xmm3 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
{revised}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The FMA double precision version of Vector Multiply *) { FMA = 1 }
    Procedure Vector_Multiply_FMA_Double( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_FMA_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { My_Result := Vector.X * Matrix[ 0, ? ] + Vector.Y * Matrix[ 1, ? ] + Vector.Z * Matrix[ 2, ? ] + Matrix[ 3, ? ] }
          Mov R8, Matrix
          Mov R9, Vector
          Mov RAx, My_Result
          VMovUPD Ymm0, [ R8 ].Remap_Matrix.Value0x0
          VMovUPD Ymm1, [ R8 ].Remap_Matrix.Value1x0
          VMovUPD Ymm2, [ R8 ].Remap_Matrix.Value2x0
          VMovUPD Ymm3, [ R8 ].Remap_Matrix.Value3x0
          VBroadcastSD Ymm4, [ R9 ]      { .Vector_3D_Type.X }
          VBroadcastSD Ymm5, [ R9 + 8 ]  { .Vector_3D_Type.Y }
          VFMAdd231PD Ymm3, Ymm0, Ymm4
          VBroadcastSD Ymm6, [ R9 + 16 ] { .Vector_3D_Type.Z }
          VFMAdd231PD Ymm3, Ymm1, Ymm5
          VFMAdd231PD Ymm3, Ymm2, Ymm6
          VMovUPD [ RAx ], Ymm3
        End [ 'RAx', 'R8', 'R9', 'Ymm0', 'Ymm1', 'Ymm2', 'Ymm3', 'Ymm4', 'Ymm5', 'Ymm6' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push ESi
         { My_Result := Vector.X * Matrix[ 0, ? ] + Vector.Y * Matrix[ 1, ? ] + Vector.Z * Matrix[ 2, ? ] + Matrix[ 3, ? ] }
          Mov EAx, Matrix
          Mov ESi, Vector
         {$IfDef KnowAVX}
          VMovUPD Ymm3, [ EAx ].Remap_Matrix.Value0x0
          VMovUPD Ymm4, [ EAx ].Remap_Matrix.Value1x0
          VMovUPD Ymm5, [ EAx ].Remap_Matrix.Value2x0
          VMovUPD Ymm6, [ EAx ].Remap_Matrix.Value3x0
          VBroadcastSD Ymm0, [ ESi ]
          Mov EAx, My_Result
          VBroadcastSD Ymm1, [ ESi + 8 ]
          VFMAdd231PD Ymm6, Ymm0, Ymm3
          VBroadcastSD Ymm2, [ ESi + 16 ]
          VFMAdd231PD Ymm6, Ymm1, Ymm4
          VFMAdd231PD Ymm6, Ymm2, Ymm5
          VMovUPD [ EAx ], Ymm6
         {$Else}
          Db $C5, $FD, $10, $18           { VMovUPD Ymm3,[EAx].Remap_Matrix.Value0x0 }
          Db $C5, $FD, $10, $60, 32       { VMovUPD Ymm4,[EAx].Remap_Matrix.Value1x0 }
          Db $C5, $FD, $10, $68, 64       { VMovUPD Ymm5,[EAx].Remap_Matrix.Value2x0 }
          Db $C5, $FD, $10, $70, 96       { VMovUPD Ymm6,[EAx].Remap_Matrix.Value3x0 }
          Db $C4, $E2, $7D, $19, $06      { VBroadcastSD Ymm0,[ESi].Vector_3D_Type.X }
          Mov EAx, My_Result
          Db $C4, $E2, $7D, $19, $4E, 8   { VBroadcastSD Ymm1,[ESi].Vector_3D_Type.Y }
          Db $C4, $E2, $FD, $B8, $F3      { VFMAdd231PD Ymm6,Ymm0,Ymm3 }
          Db $C4, $E2, $7D, $19, $56, 16  { VBroadcastSD Ymm2,[ESi].Vector_3D_Type.Z }
          Db $C4, $E2, $F5, $B8, $F4      { VFMAdd231PD Ymm6,Ymm1,Ymm4 }
          Db $C4, $E2, $ED, $B8, $F5      { VFMAdd231PD Ymm6,Ymm2,Ymm5 }
          Db $C5, $FD, $11, $30           { VMovUPD [EAx],Ymm6 }
         {$EndIf} {AVX}
          Pop ESi
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Vector Multiply *)
    Procedure Vector_Multiply_VFP_Single( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          LdR R1, Matrix
          LdR R2, My_Result
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
          FLdS S12, [ R1, Remap_Matrix.Value0x0 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x0 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x0 ]
          FLdS S15, [ R1, Remap_Matrix.Value3x0 ]
          FMulS S16, S8, S12  (* Multiply vector values *)
          FAddS S0, S15, S16
          FAddS S1, S17, S18
          FAddS S0, S0, S1
          FStS S0, [ R2, Vector_3D_Type.X ]
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          FLdS S12, [ R1, Remap_Matrix.Value0x1 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x1 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x1 ]
          FLdS S15, [ R1, Remap_Matrix.Value3x1 ]
          FMulS S16, S8, S12  (* Multiply vector values *)
          FAddS S0, S15, S16
          FAddS S1, S17, S18
          FAddS S0, S0, S1
          FStS S0, [ R2, Vector_3D_Type.Y ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          FLdS S12, [ R1, Remap_Matrix.Value0x2 ]
          FLdS S13, [ R1, Remap_Matrix.Value1x2 ]
          FLdS S14, [ R1, Remap_Matrix.Value2x2 ]
          FLdS S15, [ R1, Remap_Matrix.Value3x2 ]
          FMulS S16, S8, S12  (* Multiply vector values *)
          FAddS S0, S15, S16
          FAddS S1, S17, S18
          FAddS S0, S0, S1
          FStS S0, [ R2, Vector_3D_Type.Z ]
         (* My_Result.W := 0.0 *)
          FSubS S0, S0, S0
          FStS S0, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Vector Multiply *)
    Procedure Vector_Multiply_VFP_Double( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          LdR R1, Matrix
          LdR R2, My_Result
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
         (* My_Result.X := Vector.X * Matrix[ 0, 0 ] + Vector.Y * Matrix[ 1, 0 ] +
                           Vector.Z * Matrix[ 2, 0 ] + Matrix[ 3, 0 ] *)
          FLdD D8, [ R1, Remap_Matrix.Value0x0 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x0 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x0 ]
          FLdD D11, [ R1, Remap_Matrix.Value3x0 ]
          FMulD D12, D4, D8  (* Multiply vector values *)
          FAddD D0, D11, D12
          FAddD D1, D13, D14
          FAddD D0, D0, D1
          FStD D0, [ R2, Vector_3D_Type.X ]
         (* My_Result.Y := Vector.X * Matrix[ 0, 1 ] + Vector.Y * Matrix[ 1, 1 ] +
                           Vector.Z * Matrix[ 2, 1 ] + Matrix[ 3, 1 ] *)
          FLdD D8, [ R1, Remap_Matrix.Value0x1 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x1 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x1 ]
          FLdD D11, [ R1, Remap_Matrix.Value3x1 ]
          FMulD D12, D4, D8  (* Multiply vector values *)
          FAddD D0, D11, D12
          FAddD D1, D13, D14
          FAddD D0, D0, D1
          FStD D0, [ R2, Vector_3D_Type.Y ]
         (* My_Result.Z := Vector.X * Matrix[ 0, 2 ] + Vector.Y * Matrix[ 1, 2 ] +
                           Vector.Z * Matrix[ 2, 2 ] + Matrix[ 3, 2 ] *)
          FLdD D8, [ R1, Remap_Matrix.Value0x2 ]
          FLdD D9, [ R1, Remap_Matrix.Value1x2 ]
          FLdD D10, [ R1, Remap_Matrix.Value2x2 ]
          FLdD D11, [ R1, Remap_Matrix.Value3x2 ]
          FMulD D12, D4, D8  (* Multiply vector values *)
          FAddD D0, D11, D12
          FAddD D1, D13, D14
          FAddD D0, D0, D1
          FStD D0, [ R2, Vector_3D_Type.Z ]
         (* My_Result.W := 0.0 *)
          FSubD D1, D1, D1
          FStD D1, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'D0', 'D1', 'D4', 'D5', 'D6', 'D7', 'D8',
              'D9', 'D10', 'D11', 'D12', 'D13', 'D14', 'D15' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Vector Multiply *)
    Procedure Vector_Multiply_Neon_Single( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Vector
          LdR R1, Matrix
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VLd1.32 Q1, [ R1 ]!
          VLd1.32 Q2, [ R1 ]!
          VLd1.32 Q3, [ R1 ]!
          VLd1.32 Q4, [ R1 ]!
          LdR R0, My_Result
         (* My_Result := Vector.X * Matrix[ 0, ? ] +
                         Vector.Y * Matrix[ 1, ? ] +
                         Vector.Z * Matrix[ 2, ? ] +
                         Matrix[ 3, ? ] *)
          VMlA.F32 Q4, Q1, Q0[0]
          VMlA.F32 Q4, Q2, Q0[1]
          VMlA.F32 Q4, Q3, Q0[2]
         (* My_Result.W := 0.0 *)
          VSub.F32 S19, S19, S19  (* VSub.F32 Q4[3],Q4[3],Q4[3] *)
          VSt1.32 Q4, [ R0 ]
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32 Q0,[R0] *)
          .Long 0xF4212A8D  (* VLd1.32 Q1,[R1]! *)
          .Long 0xF4214A8D  (* VLd1.32 Q2,[R1]! *)
          .Long 0xF4216A8D  (* VLd1.32 Q3,[R1]! *)
          .Long 0xF4218A8D  (* VLd1.32 Q4,[R1]! *)
          LdR R0, My_Result
          .Long 0xF3A28140  (* VMlA.F32 Q4,Q1,D0[0] *)
          .Long 0xF3A48160  (* VMlA.F32 Q4,Q2,D0[1] *)
          .Long 0xF3A68141  (* VMlA.F32 Q4,Q3,Q0[2] *)
          .Long 0xEE799AE9  (* VSub.F32 D9[1],D9[1],D9[1] *)
          .Long 0xF4008A8F  (* VSt1.32 Q4,[R0] *)
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Matrix
          LdR X2, My_Result
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S, V2.4S, V3.4S, V4.4S }, [ X1 ]
          FMlA V4.4S, V1.4S, V0.S[0]
          FMlA V4.4S, V2.4S, V0.S[1]
          FMlA V4.4S, V3.4S, V0.S[2]
          Ins V4.S[3], WZR
          St1 { V4.4S }, [ X2 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C402821  (* Ld1 {V1.4S,V2.4S,V3.4S,V4.4S}, [X1] *)
          .Long 0x4F801024  (* FMlA V4.4S,V1.4S,V0.S[0] *)
          .Long 0x4FA01044  (* FMlA V4.4S,V2.4S,V0.S[1] *)
          .Long 0x4F801864  (* FMlA V4.4S,V3.4S,V0.S[2] *)
          .Long 0x4E1C1FE4  (* Ins V4.S[3],WZR *)
          .Long 0x4C007844  (* St1 {V4.4S},[X2] *)
         {$EndIf}
        End [ 'X0', 'X1', 'X2', 'Q0', 'Q1', 'Q2', 'Q3', 'Q4' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Vector Multiply *)
    Procedure Vector_Multiply_Neon_Double( Var Vector, My_Result: Vector_3D_Type; Var Matrix: Matrix_4x4 ); Far;
      Const
        Title = 'Vector_Multiply_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Matrix
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D, V4.2D, V5.2D }, [ X1 ], #64
          Ld1 { V6.2D, V7.2D, V8.2D, V9.2D }, [ X1 ]
          LdR X0, My_Result
         (* My_Result := Vector.X * Matrix[ 0, ? ] +
                         Vector.Y * Matrix[ 1, ? ] +
                         Vector.Z * Matrix[ 2, ? ] +
                         Matrix[ 3, ? ] *)
          FMlA V8.2D, V2.2D, V0.D[0]
          FMlA V9.2D, V3.2D, V0.D[0]
          FMlA V8.2D, V4.2D, V0.D[1]
          FMlA V9.2D, V5.2D, V0.D[1]
          FMlA V8.2D, V6.2D, V1.D[0]
          FMlA V9.2D, V7.2D, V1.D[0]
         (* My_Result.W := 0.0 *)
          Ins V9.D[1], XZR
          St1 { V8.2D, V9.2D }, [ X0 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4CDF2C22  (* Ld1 {V2.2D,V3.2D,V4.2D,V5.2D},[X1],#64 *)
          .Long 0x4C402C26  (* Ld1 {V6.2D,V7.2D,V8.2D,V9.2D},[X1] *)
          LdR X0, My_Result
          .Long 0x4FC01048  (* FMlA V8.2D,V2.2D,V0.D[0] *)
          .Long 0x4FC01069  (* FMlA V9.2D,V3.2D,V0.D[0] *)
          .Long 0x4FC01888  (* FMlA V8.2D,V4.2D,V0.D[1] *)
          .Long 0x4FC018A9  (* FMlA V9.2D,V5.2D,V0.D[1] *)
          .Long 0x4FC110C8  (* FMlA V8.2D,V6.2D,V1.D[0] *)
          .Long 0x4FC110E9  (* FMlA V9.2D,V7.2D,V1.D[0] *)
          .Long 0x4E181FE9  (* Ins V9.D[1],XZR *)
          .Long 0x4C00AC08  (* St1 {V8.2D,V9.2D},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5', 'Q6', 'Q7', 'Q8', 'Q9' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Vector scale.

    As previously defined.

***************************************)

   (* The normal version of vector scale *)
    Procedure Vector_Scale_Normal( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type );
      Const
        Title = 'Vector_Scale_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With My_Result do
          Begin
            X := Vector.X * Scale;
            Y := Vector.Y * Scale;
            Z := Vector.Z * Scale;
            W := Vector.W * Scale;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Vector Scale *)
    Procedure Vector_Scale_Single( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, Scale
        Mov ESi, Vector
        FLd dword ptr [ EDi ]
        Mov EDi, My_Result
        FLd St
        FLd St
        FLd St
        FLd dword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FStP dword ptr [ EDi ].Vector_3D_Type.X
        FLd dword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FStP dword ptr [ EDi ].Vector_3D_Type.Y
        FLd dword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FStP dword ptr [ EDi ].Vector_3D_Type.Z
        FLd dword ptr [ ESi ].Vector_3D_Type.W
        FMulP
        FStP dword ptr [ EDi ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        LEA EDi, Scale
        Mov ESi, Vector
        FLd dword ptr [ EDi ]
        Mov EDi, My_Result
        FLd St
        FLd St
        FLd St
        FMul dword ptr [ ESi ].Vector_3D_Type.X
        FStP dword ptr [ EDi ].Vector_3D_Type.X
        FMul dword ptr [ ESi ].Vector_3D_Type.Y
        FStP dword ptr [ EDi ].Vector_3D_Type.Y
        FMul dword ptr [ ESi ].Vector_3D_Type.Z
        FStP dword ptr [ EDi ].Vector_3D_Type.Z
        FMul dword ptr [ ESi ].Vector_3D_Type.W
        FStP dword ptr [ EDi ].Vector_3D_Type.W
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Vector
        FLd Scale
        LEs Di, My_Result
        FLd St
        FLd St
        FLd St
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.X
        FStP dword ptr [ Es:Di ].Vector_3D_Type.X
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Y
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.Z
        FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul dword ptr [ Ds:Si ].Vector_3D_Type.W
        FStP dword ptr [ Es:Di ].Vector_3D_Type.W
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          LEA RDx, Scale
          Mov RSi, Vector
          FLd dword ptr [ RDx ]
          Mov RDx, My_Result
          FLd St
          FLd St
          FLd St
          FMul dword ptr [ RSi ].Vector_3D_Type.X
          FStP dword ptr [ RDx ].Vector_3D_Type.X
          FMul dword ptr [ RSi ].Vector_3D_Type.Y
          FStP dword ptr [ RDx ].Vector_3D_Type.Y
          FMul dword ptr [ RSi ].Vector_3D_Type.Z
          FStP dword ptr [ RDx ].Vector_3D_Type.Z
          FMul dword ptr [ RSi ].Vector_3D_Type.W
          FStP dword ptr [ RDx ].Vector_3D_Type.W
          FWait
        End [ 'RDx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Vector
          LdR R1, My_Result
          LdFS F2, Scale
          LdFS F0, [ R0, Vector_3D_Type.X ]
          MuFS F0, F0, F2
          LdFS F1, [ R0, Vector_3D_Type.Y ]
          StFS F0, [ R1, Vector_3D_Type.X ]
          MuFS F1, F1, F2
          LdFS F0, [ R0, Vector_3D_Type.Z ]
          StFS F1, [ R1, Vector_3D_Type.Y ]
          MuFS F0, F0, F2
          LdFS F1, [ R0, Vector_3D_Type.W ]
          StFS F0, [ R1, Vector_3D_Type.Z ]
          MuFS F1, F1, F2
          StFS F1, [ R1, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdS S4, Scale
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulS S0, S0, S4
          FMulS S1, S1, S4
          FMulS S2, S2, S4
          FMulS S3, S3, S4
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'D0', 'D1', 'D2' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Scale;
            Y := Vector.Y * Scale;
            Z := Vector.Z * Scale;
            W := Vector.W * Scale;
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, My_Result
          LdR S4, Scale
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          FMul S0, S0, S4
          FMul S1, S1, S4
          FMul S2, S2, S4
          FMul S3, S3, S4
          StP S0, S1, [ X1, Vector_3D_Type.X ]
          StP S2, S3, [ X1, Vector_3d_Type.Z ]
        End [ 'X0', 'X1', 'S0', 'S1', 'S2', 'S3', 'S4' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Scale;
            Y := Vector.Y * Scale;
            Z := Vector.Z * Scale;
            W := Vector.W * Scale;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The double precision version of Vector Scale *)
    Procedure Vector_Scale_Double( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, Scale
        Mov ESi, Vector
        FLd qword ptr [ EDi ]
        Mov EDi, My_Result
        FLd St
        FLd St
        FLd St
        FLd qword ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FStP qword ptr [ EDi ].Vector_3D_Type.X
        FLd qword ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FStP qword ptr [ EDi ].Vector_3D_Type.Y
        FLd qword ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FStP qword ptr [ EDi ].Vector_3D_Type.Z
        FLd qword ptr [ ESi ].Vector_3D_Type.W
        FMulP
        FStP qword ptr [ EDi ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        LEA EDi, Scale
        Mov ESi, Vector
        FLd qword ptr [ EDi ]
        Mov EDi, My_Result
        FLd St
        FLd St
        FLd St
        FMul qword ptr [ ESi ].Vector_3D_Type.X
        FStP qword ptr [ EDi ].Vector_3D_Type.X
        FMul qword ptr [ ESi ].Vector_3D_Type.Y
        FStP qword ptr [ EDi ].Vector_3D_Type.Y
        FMul qword ptr [ ESi ].Vector_3D_Type.Z
        FStP qword ptr [ EDi ].Vector_3D_Type.Z
        FMul qword ptr [ ESi ].Vector_3D_Type.W
        FStP qword ptr [ EDi ].Vector_3D_Type.W
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Vector
        FLd Scale
        LEs Di, My_Result
        FLd St
        FLd St
        FLd St
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.X
        FStP qword ptr [ Es:Di ].Vector_3D_Type.X
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Y
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.Z
        FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
        FMul qword ptr [ Ds:Si ].Vector_3D_Type.W
        FStP qword ptr [ Es:Di ].Vector_3D_Type.W
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_Double starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          LEA RAx, Scale
          Mov RSi, Vector
          FLd qword ptr [ RAx ]
          Mov RAx, My_Result
          FLd St
          FLd St
          FLd St
          FMul qword ptr [ RSi ].Vector_3D_Type.X
          FStP qword ptr [ RAx ].Vector_3D_Type.X
          FMul qword ptr [ RSi ].Vector_3D_Type.Y
          FStP qword ptr [ RAx ].Vector_3D_Type.Y
          FMul qword ptr [ RSi ].Vector_3D_Type.Z
          FStP qword ptr [ RAx ].Vector_3D_Type.Z
          FMul qword ptr [ RSi ].Vector_3D_Type.W
          FStP qword ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Vector
          LdR R1, My_Result
          LdFD F2, Scale
          LdFD F0, [ R0, Vector_3D_Type.X ]
          MuFD F0, F0, F2
          LdFD F1, [ R0, Vector_3D_Type.Y ]
          StFD F0, [ R1, Vector_3D_Type.X ]
          MuFD F1, F1, F2
          LdFD F0, [ R0, Vector_3D_Type.Z ]
          StFD F1, [ R1, Vector_3D_Type.Y ]
          MuFD F0, F0, F2
          LdFD F1, [ R0, Vector_3D_Type.W ]
          StFD F0, [ R1, Vector_3D_Type.Z ]
          MuFD F1, F1, F2
          StFD F1, [ R1, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdD D4, Scale
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          LdR R0, My_Result
          FMulD D0, D0, D4
          FMulD D1, D1, D4
          FMulD D2, D2, D4
          FMulD D3, D3, D4
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Y ]
          FStD D2, [ R0, Vector_3D_Type.Z ]
          FStD D3, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'D0', 'D1', 'D2', 'D3', 'D4' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Scale;
            Y := Vector.Y * Scale;
            Z := Vector.Z * Scale;
            W := Vector.W * Scale;
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, My_Result
          LdR D4, Scale
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          FMul D0, D0, D4
          FMul D1, D1, D4
          FMul D2, D2, D4
          FMul D3, D3, D4
          StP D0, D1, [ X1, Vector_3D_Type.X ]
          StP D2, D3, [ X1, Vector_3d_Type.Z ]
        End [ 'X0', 'X1', 'D0', 'D1', 'D2', 'D3', 'D4' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Scale;
            Y := Vector.Y * Scale;
            Z := Vector.Z * Scale;
            W := Vector.W * Scale;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_Double finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The extended precision version of Vector Scale *)
    Procedure Vector_Scale_Extended( Var Vector: Vector_3D_Type; Scale: My_Real_Type;
                                          Var My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
      Assembler;
     {$IfDef SpeedPascal}
      Asm
        Mov EDi, Scale
        Mov ESi, Vector
        FLd tbyte ptr [ EDi ]
        Mov EDi, My_Result
        FLd St
        FLd St
        FLd St
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.W
        FWait
      End;
     {$Else}
      Asm
        Push EDi
        Push ESi
        LEA EDi, Scale
        Mov ESi, Vector
        FLd tbyte ptr [ EDi ]
        Mov EDi, My_Result
        FLd St
        FLd St
        FLd St
        FLd tbyte ptr [ ESi ].Vector_3D_Type.X
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.X
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.Y
        FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.Z
        FLd tbyte ptr [ ESi ].Vector_3D_Type.W
        FMulP
        FStP tbyte ptr [ EDi ].Vector_3D_Type.W
        Pop ESi
        Pop EDi
        FWait
      End;
     {$EndIf} {SP}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Push Ds
        LDs Si, Vector
        FLd Scale
        LEs Di, My_Result
        FLd St
        FLd St
        FLd St
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
        FMulP
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
        FMulP
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
        FMulP
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
        FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
        FMulP
        FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
        Pop Ds
        FWait
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_Extended starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          LEA RAx, Scale
          Mov RSi, Vector
          FLd tbyte ptr [ RAx ]
          Mov RAx, My_Result
          FLd St
          FLd St
          FLd St
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FMulP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FMulP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FMulP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.W
          FMulP
          FStP tbyte ptr [ RAx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RSi', 'St(0)', 'St(1)', 'St(2)', 'St(3)' ];
       {$Else}
        With My_Result do
          Begin
            X := Vector.X * Scale;
            Y := Vector.Y * Scale;
            Z := Vector.Z * Scale;
            W := Vector.W * Scale;
          End;
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_Extended finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

   (* The 3Dnow single precision version of Vector Scale *)
    Procedure Vector_Scale_3DNow_Single( Var Vector: Vector_3D_Type; Scale: My_Real_Type;
                                         Var My_Result: Vector_3D_Type ); Far;
     {$IfDef Intel32}
     {$IfDef SpeedPascal}
      Assembler;
      Asm
        Mov ESi, Scale
        Db $0F, $6E, $06          { MovD MM0,[ESi] }
        Mov EDi, My_Result
        Db $0F, $62, $C0          { PUnPckHDQ MM0,MM0 }
        Mov ESi, Vector
        Db $0F, $7F, $C1          { MovQ MM1,MM0 }
        Db $0F, $0F, $06, $B4     { PFMul MM0,[ESi].Vector_3D_Type.X }
        Db $0F, $0F, $4E, 8, $B4  { PFMul MM1,[ESi].Vector_3D_Type.Z }
        Db $0F, $7F, $07          { MovQ [EDi].Vector_3D_Type.X,MM0 }
        Db $0F, $7F, $4F, 8       { MovQ [EDi].Vector_3D_Type.Z,MM1 }
        Dw $0E0F
      End;
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_3DNow_Single starting' );
       {$EndIf}
        Asm
          Push ESi
          Push EDi
          LEA ESi, Scale
          Db $0F, $6E, $06          { MovD MM0,[ESi] }
          Mov EDi, My_Result
          Db $0F, $62, $C0          { PUnPckHDQ MM0,MM0 }
          Mov ESi, Vector
          Db $0F, $7F, $C1          { MovQ MM1,MM0 }
          Db $0F, $0F, $06, $B4     { PFMul MM0,[ESi].Vector_3D_Type.X }
          Db $0F, $0F, $4E, 8, $B4  { PFMul MM1,[ESi].Vector_3D_Type.Z }
          Db $0F, $7F, $07          { MovQ [EDi].Vector_3D_Type.X,MM0 }
          Db $0F, $7F, $4F, 8       { MovQ [EDi].Vector_3D_Type.Z,MM1 }
          Dw FEMMS
          Pop EDi
          Pop ESi
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {SP}
     {$Else}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_3DNow_Single starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          LEA RAx, Scale
          MovD MM0, [ RAx ]
          PUnPckHDQ MM0, MM0
          Mov RAx, Vector
          MovQ MM1, MM0
          PFMul MM0, [ RAx ].Vector_3D_Type.X
          PFMul MM1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          MovQ [ RAx ].Vector_3D_Type.X, MM0
          MovQ [ RAx ].Vector_3D_Type.Z, MM1
          FEMMS
        End [ 'RAx', 'MM0', 'MM1' ];
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Vector_Scale_3DNow_Single finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel32}

   (* The SSE single precision version of Vector Scale *)  {SSE=2}
    Procedure Vector_Scale_SSE_Single( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Vector
          MovSS Xmm0, Scale
          MovUPS Xmm1, [ R8 ]
          ShufPS Xmm0, Xmm0, 0
          Mov R8, My_Result
          MulPS Xmm0, Xmm1
          MovUPS [ R8 ], Xmm0
        End [ 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
         {$IfDef KnowSSE}
          MovSS Xmm0, Scale
          Mov EAx, Vector
          ShufPS Xmm0, Xmm0, 0
          MovUPS Xmm1, [ EAx ]
          Mov EAx, My_Result
          MulPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          LEA EAx, Scale
          Db $F3, $0F, $10, $00  { MovSS Xmm0,[EAx] }
          Mov EAx, Vector
          Db $0F, $C6, $C0, 0    { ShufPS Xmm0,Xmm0,0 }
          Db $0F, $10, $08       { MovUPS Xmm1,[EAx] }
          Mov EAx, My_Result
          Db $0F, $59, $C1       { MulPS Xmm0,Xmm1 }
          Db $0F, $11, $00       { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The SSE double precision version of Vector Scale *)  {SSE=3}
    Procedure Vector_Scale_SSE_Double( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Vector
          MovDDup Xmm2, Scale
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, My_Result
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovUPD [ RAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ RAx ].Vector_3D_Type.Z, Xmm1
        End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
         {$IfDef KnowSSE}
          Mov EAx, Vector
          MovDDup Xmm2, Scale
          MovUPD Xmm0, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.Z
          Mov EAx, My_Result
          MulPD Xmm0, Xmm2
          MulPD Xmm1, Xmm2
          MovUPD [ EAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm1
         {$Else}
          LEA EAx, Scale
          Db $F2, $0F, $12, $10      { MovDDup Xmm2,[EAx] }
          Mov EAx, Vector
          Db $66, $0F, $10, $00      { MovUPD Xmm0,[EAx] }
          Db $66, $0F, $10, $48, 16  { MovUPD Xmm1,[EAx].Vector_3D_Type.Z }
          Mov EAx, My_Result
          Db $66, $0F, $59, $C2      { MulPD Xmm0,Xmm2 }
          Db $66, $0F, $59, $CA      { MulPD Xmm1,Xmm2 }
          Db $66, $0F, $11, $00      { MovUPD [EAx],Xmm0 }
          Db $66, $0F, $11, $48, 16  { MovUPD [EAx].Vector_3D_Type.Z,Xmm1 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX single precision version of Vector Scale *)  {AVX=2}
    Procedure Vector_Scale_AVX_Single( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_AVX_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Vector
          LEA RAx, Scale
          MovUPS Xmm0, [ R8 ]
          VBroadcastSS Xmm1, [ RAx ]
          Mov RAx, My_Result
          MulPS Xmm0, Xmm1
          MovUPS [ RAx ], Xmm0
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          LEA EAx, Scale
         {$IfDef KnowSSE}
          VBroadcastSS Xmm0, [ EAx ]
          Mov EAx, Vector
          MovUPS Xmm1, [ EAx ]
          Mov EAx, My_Result
          MulPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          Db $C4, $E2, $79, $18, $00  { VBroadcastSS Xmm0,[EAx] }
          Mov EAx, Vector
          Db $0F, $10, $08            { MovUPS Xmm1,[EAx] }
          Mov EAx, My_Result
          Db $0F, $59, $C1            { MulPS Xmm0,Xmm1 }
          Db $0F, $11, $00            { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The AVX double precision version of Vector Scale *)  {AVX=1}
    Procedure Vector_Scale_AVX_Double( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Vector
          LEA R8, Scale
          VMovUPD Ymm0, [ RAx ]
          VBroadcastSD Ymm1, [ R8 ]
          Mov R9, My_Result
          VMulPD Ymm0, Ymm0, Ymm1
          VMovUPD [ R9 ], Ymm0
        End [ 'RAx', 'R8', 'R9', 'Ymm0', 'Ymm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          LEA EAx, Scale
         {$IfDef KnowAVX}
          VBroadcastSD Ymm1, [ EAx ]
          Mov EAx, Vector
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, My_Result
          VMulPD Ymm0, Ymm0, Ymm1
          VMovUPD [ EAx ], Ymm0
         {$Else}
          Db $C4, $E2, $7D, $19, $08  { VBroadcastSD Ymm1,[EAx] }
          Mov EAx, Vector
          Db $C5, $FD, $10, $00       { VMovUPD Ymm0,[EAx] }
          Mov EAx, My_Result
          Db $C5, $FD, $59, $C1       { VMulPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $11, $00       { VMovUPD [EAx],Ymm0 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP single precision version of Vector Scale *)
    Procedure Vector_Scale_VFP_Single( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdS S0, Scale
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          LdR R0, My_Result
          FMulS S8, S8, S0  (* This Multiplies the vector with the scalar value *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'D0', 'D4', 'D5' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The VFP double precision version of Vector Scale *)
    Procedure Vector_Scale_VFP_Double( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdD D0, Scale
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          LdR R0, My_Result
          FMulD D4, D4, D0  (* This multiplies the vector elements with a scalar value *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Y ]
          FStD D6, [ R0, Vector_3D_Type.Z ]
          FStD D7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'D0', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        My_Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon single precision version of Vector Scale *)
    Procedure Vector_Scale_Neon_Single( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Vector
          LdR R1, Scale
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          LdR R0, My_Result
          VDup.32 Q1, R1
          VMul.F32 Q0, Q0, Q1
          VSt1.32 Q0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32 Q0,[R0] *)
          LdR R0, My_Result
          .Long 0xEEA21B10  (* VDup.32 Q1,R1 *)
          .Long 0xF3000D52  (* VMul.F32 Q0,Q0,Q1 *)
          .Long 0xF4000A8F  (* VSt1.32 Q0,[R0] *)
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR W1, Scale
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Dup V1.4S, W1
          LdR X0, My_Result
          FMul V0.4S, V0.4S, V1.4S
          St1 { V0.4S }, [ X0 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4E040C21  (* Dup V1.4S,W1 *)
          LdR X0, My_Result
          .Long 0x6E21DC00  (* FMul V0.4S,V0.4S,V1.4S *)
          .Long 0x4C007800  (* St1 {V0.4S},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The Neon double precision version of Vector Scale *)
    Procedure Vector_Scale_Neon_Double( Var Vector: Vector_3D_Type; Scale: My_Real_Type; Var My_Result: Vector_3D_Type ); Far;
      Const
        Title = 'Vector_Scale_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Scale
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Dup V2.2D, X1
          LdR X0, My_Result
          FMul V0.2D, V0.2D, V2.2D
          FMul V1.2D, V1.2D, V2.2D
          St1 { V0.2D, V1.2D }, [ X0 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4E080C22  (* Dup V2.2D,X1 *)
          LdR X0, My_Result
          .Long 0x6E62DC00  (* FMul V0.2D,V0.2D,V2.2D *)
          .Long 0x6E62DC21  (* FMul V1.2D,V1.2D,V2.2D *)
          .Long 0x4C00AC00  (* St1 {V0.2D,V1.2D},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Functions:  Same?

    As previously defined.

***************************************)

   (* The normal version of same *)
    Function Same_Normal( Var Vector1, Vector2: Vector_3D_Type ): Boolean;
      Const
        Title = 'Same_Normal';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        The_Result := ( Vector1.X = Vector2.X ) and ( Vector1.Y = Vector2.Y ) and
                      ( Vector1.Z = Vector2.Z ) and ( Vector1.W = Vector2.W );
        Same_Normal := The_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, Result is', The_Result );
       {$EndIf}
      End;

   (* the single precision version of Same *)
    Function Same_Single( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_Single';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector1
          Mov RBx, Vector2
         { If Vector1.X <> Vector2.X then exit }
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FLd dword ptr [ RBx ].Vector_3D_Type.X
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.Y <> Vector2.Y then exit }
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FLd dword ptr [ RBx ].Vector_3D_Type.Y
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.Z <> Vector2.Z then exit }
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FLd dword ptr [ RBx ].Vector_3D_Type.Z
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.W <> Vector2.W then exit }
          FLd dword ptr [ RSi ].Vector_3D_Type.W
          FLd dword ptr [ RBx ].Vector_3D_Type.W
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          @Out:
         { Set the result }
          SetE The_Result
        End [ 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov The_Result, 0
          Mov ESi, Vector1
          Mov EBx, Vector2
          FLd dword ptr [ ESi ].Vector_3D_Type.X
          FComP dword ptr [ EBx ].Vector_3D_Type.X
          FStSW Ax
          SahF
          JNE !Out
          FLd dword ptr [ ESi ].Vector_3D_Type.Y
          FComP dword ptr [ EBx ].Vector_3D_Type.Y
          FStSW Ax
          SahF
          JNE !Out
          FLd dword ptr [ ESi ].Vector_3D_Type.Z
          FComP dword ptr [ EBx ].Vector_3D_Type.Z
          FStSW Ax
          SahF
          JNE !Out
          FLd dword ptr [ ESi ].Vector_3D_Type.W
          FComP dword ptr [ EBx ].Vector_3D_Type.W
          FStSW Ax
          SahF
          JNE !Out
          Mov The_Result, 1
          !Out:
        End;
       {$Else}
        Asm
          Push EAx
          Push ESi
          Push EBx
          Mov ESi, Vector1
          Mov EBx, Vector2
         { If Vector1.X <> Vector2.X then exit }
          FLd dword ptr [ ESi ].Vector_3D_Type.X
          FComP dword ptr[ EBx ].Vector_3D_Type.X
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.Y <> Vector2.Y then exit }
          FLd dword ptr [ ESi ].Vector_3D_Type.Y
          FComP dword ptr[ EBx ].Vector_3D_Type.Y
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.Z <> Vector2.Z then exit }
          FLd dword ptr [ ESi ].Vector_3D_Type.Z
          FComP dword ptr[ EBx ].Vector_3D_Type.Z
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.W <> Vector2.W then exit }
          FLd dword ptr [ ESi ].Vector_3D_Type.W
          FComP dword ptr[ EBx ].Vector_3D_Type.W
          FStSw Ax
          SahF
          @Out:
         { Set the result }
          SetE The_Result
          Pop EBx
          Pop ESi
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
         { The_Result := false }
          Mov The_Result, False
          LEs Si, Vector1
          LDs Di, Vector2
         { If Vector1.X <> Vector2.X then exit }
          FLd dword ptr [ Es:Si ].Vector_3D_Type.X
          FComP dword ptr [ Ds:Di ].Vector_3D_Type.X
          FStSw Ax
          SahF
          JNE @Done
         { If Vector1.Y <> Vector2.Y then exit }
          FLd dword ptr [ Es:Si ].Vector_3D_Type.Y
          FComP dword ptr [ Ds:Di ].Vector_3D_Type.Y
          FStSw Ax
          SahF
          JNE @Done
         { If Vector1.Z <> Vector2.Z then exit }
          FLd dword ptr [ Es:Si ].Vector_3D_Type.Z
          FComP dword ptr [ Ds:Di ].Vector_3D_Type.Z
          FStSw Ax
          SahF
          JNE @Done
         { If Vector1.W <> Vector2.W then  exit}
          FLd dword ptr [ Es:Si ].Vector_3D_Type.W
          FComP dword ptr [ Ds:Di ].Vector_3D_Type.W
          FStSw Ax
          SahF
          JNE @Done
         { The_Result := true }
          Mov The_Result, True
          @Done:
          Pop Ds
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Vector1
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R0, Vector_3D_Type.Y ]
          LdFS F2, [ R0, Vector_3D_Type.Z ]
          LdFS F3, [ R0, Vector_3D_Type.W ]
          LdR R0, Vector2
          LdFS F4, [ R0, Vector_3D_Type.X ]
          LdFS F5, [ R0, Vector_3D_Type.Y ]
          LdFS F6, [ R0, Vector_3D_Type.Z ]
          LdFS F7, [ R0, Vector_3D_Type.W ]
          Mov R0, #1
          CmF F0, F4
          MovNE R0, #0
          CmF F1, F5
          MovNE R0, #0
          CmF F2, F6
          MovNE R0, #0
          CmF F3, F7
          MovNE R0, #0
          StR R0, The_Result
        End [ 'R0', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector1
          LdR R1, Vector2
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          FLdD D2, [ R1, Vector_3D_Type.X ]
          FLdD D3, [ R1, Vector_3D_Type.Z ]
          Mov R0, False
          FCmpS S0, S4
          FMStat
          BNE .LDone
          FCmpS S1, S5
          FMStat
          BNE .LDone
          FCmpS S2, S6
          FMStat
          BNE .LDone
          FCmpS S3, S7
          FMStat
          MovEq R0, True
          .LDone:
          StRB R0, The_Result
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        The_Result := ( Vector1.X = Vector2.X ) and ( Vector1.Y = Vector2.Y ) and
                      ( Vector1.Z = Vector2.Z ) and ( Vector1.W = Vector2.W );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector1
          LdR X1, Vector2
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          LdP S6, S7, [ X1, Vector_3D_Type.Z ]
          Mov W0, False
          FCmp S0, S4 (* Compare X values *)
          B.NE .LDone
          FCmp S1, S5 (* Compare Y values *)
          B.NE .LDone
          FCmp S2, S6 (* Compare Z values *)
          B.NE .LDone
          FCmp S3, S7 (* Compare W values *)
          B.NE .LDone
          Mov W0, True
          .LDone:
          StRB W0, The_Result
        End [ 'X0', 'X1', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
       {$Else}
        The_Result := ( Vector1.X = Vector2.X ) and ( Vector1.Y = Vector2.Y ) and
                      ( Vector1.Z = Vector2.Z ) and ( Vector1.W = Vector2.W );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        Same_Single := The_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, Result is', The_Result );
       {$EndIf}
      End;

   (* The double precision version of Same *)
    Function Same_Double( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_Double';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector1
          Mov RBx, Vector2
         { If Vector1.X <> Vector2.X then exit }
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FLd qword ptr [ RBx ].Vector_3D_Type.X
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.Y <> Vector2.Y then exit }
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FLd qword ptr [ RBx ].Vector_3D_Type.Y
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.Z <> Vector2.Z then exit }
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FLd qword ptr [ RBx ].Vector_3D_Type.Z
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.W <> Vector2.W then exit }
          FLd qword ptr [ RSi ].Vector_3D_Type.W
          FLd qword ptr [ RBx ].Vector_3D_Type.W
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          @Out:
         { Set the result }
          SetE The_Result
        End [ 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov The_Result, 1
          Mov ESi, Vector1
          Mov EBx, Vector2
          FLd qword ptr [ ESi ].Vector_3D_Type.X
          FLd qword ptr [ EBx ].Vector_3D_Type.X
          FComPP
          FStSW Ax
          SahF
          JE !Over1
          Mov The_Result, 0
          Jmp !Over4
          !Over1:
          FLd qword ptr [ ESi ].Vector_3D_Type.Y
          FLd qword ptr [ EBx ].Vector_3D_Type.Y
          FComPP
          FStSW Ax
          SahF
          JE !Over2
          Mov The_Result, 0
          Jmp !Over4
          !Over2:
          FLd qword ptr [ ESi ].Vector_3D_Type.Z
          FLd qword ptr [ EBx ].Vector_3D_Type.Z
          FComPP
          FStSW Ax
          SahF
          JE !Over3
          Mov The_Result, 0
          Jmp !Over4
          !Over3:
          FLd qword ptr [ ESi ].Vector_3D_Type.W
          FLd qword ptr [ EBx ].Vector_3D_Type.W
          FComPP
          FStSW Ax
          SahF
          JE !Over4
          Mov The_Result, 0
          !Over4:
        End;
       {$Else}
        Asm
          Push EAx
          Push ESi
          Push EBx
          Mov ESi, Vector1
          Mov EBx, Vector2
         { If Vector1.X <> Vector2.X then exit }
          FLd qword ptr [ ESi ].Vector_3D_Type.X
          FComP qword ptr [ EBx ].Vector_3D_Type.X
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.Y <> Vector2.Y then exit }
          FLd qword ptr [ ESi ].Vector_3D_Type.Y
          FComP qword ptr [ EBx ].Vector_3D_Type.Y
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.Z <> Vector2.Z then exit }
          FLd qword ptr [ ESi ].Vector_3D_Type.Z
          FComP qword ptr [ EBx ].Vector_3D_Type.Z
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.W <> Vector2.W then exit }
          FLd qword ptr [ ESi ].Vector_3D_Type.W
          FComP qword ptr [ EBx ].Vector_3D_Type.W
          FStSw Ax
          SahF
          @Out:
         { Set the result }
          SetE The_Result
          Pop EBx
          Pop ESi
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LEs Si, Vector1
          LDs Di, Vector2
         { The_Result := false }
          Mov The_Result, False
         { If Vector1.X <> Vector2.X then exit }
          FLd qword ptr [ Es:Si ].Vector_3D_Type.X
          FComP qword ptr [ Ds:Di ].Vector_3D_Type.X
          FStSw Ax
          SahF
          JNE @Done
         { If Vector1.Y <> Vector2.Y then exit }
          FLd qword ptr [ Es:Si ].Vector_3D_Type.Y
          FComP qword ptr [ Ds:Di ].Vector_3D_Type.Y
          FStSw Ax
          SahF
          JNE @Done
         { If Vector1.Z <> Vector2.Z then exit }
          FLd qword ptr [ Es:Si ].Vector_3D_Type.Z
          FComP qword ptr [ Ds:Di ].Vector_3D_Type.Z
          FStSw Ax
          SahF
          JNE @Done
         { If Vector1.W <> Vector2.W then exit }
          FLd qword ptr [ Es:Si ].Vector_3D_Type.W
          FComP qword ptr [ Ds:Di ].Vector_3D_Type.W
          FStSw Ax
          SahF
          JNE @Done
         { The_Result := true }
          Mov The_Result, True
          @Done:
          Pop Ds
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Vector1
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R0, Vector_3D_Type.Y ]
          LdFD F2, [ R0, Vector_3D_Type.Z ]
          LdFD F3, [ R0, Vector_3D_Type.W ]
          LdR R0, Vector2
          LdFD F4, [ R0, Vector_3D_Type.X ]
          LdFD F5, [ R0, Vector_3D_Type.Y ]
          LdFD F6, [ R0, Vector_3D_Type.Z ]
          LdFD F7, [ R0, Vector_3D_Type.W ]
          Mov R0, #1
          CmF F0, F4
          MovNE R0, #0
          CmF F1, F5
          MovNE R0, #0
          CmF F2, F6
          MovNE R0, #0
          CmF F3, F7
          MovNE R0, #0
          StRB R0, The_Result
        End [ 'R0', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector1
          LdR R1, Vector2
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          FLdD D4, [ R1, Vector_3D_Type.X ]
          FLdD D5, [ R1, Vector_3D_Type.Y ]
          FLdD D6, [ R1, Vector_3D_Type.Z ]
          FLdD D7, [ R1, Vector_3D_Type.W ]
          Mov R0, False
          FCmpD D0, D4
          FMStat
          BNE .LDone
          FCmpD D1, D5
          FMStat
          BNE .LDone
          FCmpD D2, D6
          FMStat
          BNE .LDone
          FCmpD D3, D7
          FMStat
          MovEq R0, True
          .LDone:
          StRB R0, The_Result
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        The_Result := ( Vector1.X = Vector2.X ) and ( Vector1.Y = Vector2.Y ) and
                      ( Vector1.Z = Vector2.Z ) and ( Vector1.W = Vector2.W );
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector1
          LdR X1, Vector2
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D4, D5, [ X1, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          LdP D6, D7, [ X1, Vector_3D_Type.Z ]
          Mov W0, False
          FCmp D0, D4 (* Compare X values *)
          B.NE .LDone
          FCmp D1, D5 (* Compare Y values *)
          B.NE .LDone
          FCmp D2, D6 (* Compare Z values *)
          B.NE .LDone
          FCmp D3, D7 (* Compare W values *)
          B.NE .LDone
          Mov W0, True
          .LDone:
          StRB W0, The_Result
        End [ 'X0', 'X1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        The_Result := ( Vector1.X = Vector2.X ) and ( Vector1.Y = Vector2.Y ) and
                      ( Vector1.Z = Vector2.Z ) and ( Vector1.W = Vector2.W );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        Same_Double := The_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, Result is', The_Result );
       {$EndIf}
      End;

   (* The extended precision version of Same *)
    Function Same_Extended( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_Extended';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector1
          Mov RBx, Vector2
         { If Vector1.X <> Vector2.X then exit }
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.Y <> Vector2.Y then exit }
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.Z <> Vector2.Z then exit }
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          JNE @Out
         { If Vector1.W <> Vector2.W then exit }
          FLd tbyte ptr [ RSi ].Vector_3D_Type.W
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FComI  { This sets the flags directly }
          FComPP { Just for a double register pop }
          @Out:
         { Set the result }
          SetE The_Result
        End [ 'RBx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov The_Result, 1
          Mov ESi, Vector1
          Mov EBx, Vector2
          FLd tbyte ptr [ ESi ].Vector_3D_Type.X
          FLd tbyte ptr [ EBx ].Vector_3D_Type.X
          FComPP
          FStSW Ax
          SahF
          JE !Over1
          Mov The_Result, 0
          Jmp !Over4
          !Over1:
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Y
          FComPP
          FStSW Ax
          SahF
          JE !Over2
          Mov The_Result, 0
          Jmp !Over4
          !Over2:
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Z
          FComPP
          FStSW Ax
          SahF
          JE !Over3
          Mov The_Result, 0
          Jmp !Over4
          !Over3:
          FLd tbyte ptr [ ESi ].Vector_3D_Type.W
          FLd tbyte ptr [ EBx ].Vector_3D_Type.W
          FComPP
          FStSW Ax
          SahF
          JE !Over4
          Mov The_Result, 0
          !Over4:
        End;
       {$Else}
        Asm
          Push EAx
          Push ESi
          Push EBx
          Mov ESi, Vector1
          Mov EBx, Vector2
         { If Vector1.X <> Vector2.X then exit }
          FLd tbyte ptr [ ESi ].Vector_3D_Type.X
          FLd tbyte ptr [ EBx ].Vector_3D_Type.X
          FComPP
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.Y <> Vector2.Y then exit }
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Y
          FComPP
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.Z <> Vector2.Z then exit }
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Z
          FComPP
          FStSw Ax
          SahF
          JNE @Out
         { If Vector1.W <> Vector2.W then exit }
          FLd tbyte ptr [ ESi ].Vector_3D_Type.W
          FLd tbyte ptr [ EBx ].Vector_3D_Type.W
          FComPP
          FStSw Ax
          SahF
          @Out:
         { Set the result }
          SetE The_Result
          Pop EBx
          Pop ESi
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
        The_Result := ( Vector1.X = Vector2.X ) and ( Vector1.Y = Vector2.Y ) and
                      ( Vector1.Z = Vector2.Z ) and ( Vector1.W = Vector2.W );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        Same_Extended := The_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, Result is', The_Result );
       {$EndIf}
      End;

   (* the single precision SSE version of Same *)  {SSE=1}
    Function Same_SSE_Single( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_SSE_Single';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Vector1
          Mov R8, Vector2
          MovUPS Xmm0, [ RAx ]
          MovUPS Xmm1, [ R8 ]
          CmpNEqPS Xmm0, Xmm1
          MovMskPS EAx, Xmm0
          Or EAx, EAx
          SetZ @Result
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Push EAx
          Push EBx
          Mov EAx, Vector1
          Mov EBx, Vector2
          Db $F3, $0F, $10, $00      { MovSS Xmm0,[EAx] }
          Db $0F, $2F, $03           { ComISS Xmm0,[EBx] }
          JP !Set_False
          JNE !Set_False
          Db $F3, $0F, $10, $40, 4   { MovSS Xmm0,[EAx+4] }
          Db $0F, $2F, $43, 4        { ComISS Xmm0,[EBx+4] }
          JP !Set_False
          JNE !Set_False
          Db $F3, $0F, $10, $40, 8   { MovSS Xmm0,[EAx+8] }
          Db $0F, $2F, $43, 8        { ComISS Xmm0,[EBx+8] }
          JP !Set_False
          JNE !Set_False
          Db $F3, $0F, $10, $40, 12  { MovSS Xmm0,[EAx+12] }
          Db $0F, $2F, $43, 12       { ComISS Xmm0,[EBx+12] }
          JP !Set_False
          JNE !Set_False
          Mov The_Result, 1
          Jmp !Out
          !Set_False:
          Mov The_Result, 0
          !Out:
          Pop EBx
          Pop EAx
        End;
       {$Else}
        Asm
          Push ECx
          Mov ECx, Vector1
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ ECx ]
          Mov ECx, Vector2
          MovUPS Xmm1, [ ECx ]
          CmpNEqPS Xmm0, Xmm1
          MovMskPS ECx, Xmm0
         {$Else}
          Db $0F, $10, $01       { MovUPS Xmm0,[ECx] }
          Mov ECx, Vector2
          Db $0F, $10, $09       { MovUPS Xmm1,[ECx] }
          Db $0F, $C2, $C1, $04  { CmpNEqPS Xmm0,Xmm1 }
          Db $0F, $50, $C8       { MovMskPS ECx,Xmm0 }
         {$EndIf} {SSE}
          Or ECx, ECx
          SetZ The_Result
          Pop ECx
        End;
       {$EndIf} {SP}
        Same_SSE_Single := The_Result;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, Result is', The_Result );
       {$EndIf}
      End;

   (* The double precision SSE version of Same *)  {SSE=2}
    Function Same_SSE_Double( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_SSE_Double';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RBx, Vector1
          Mov RCx, Vector2
          MovUPD Xmm0, [ RBx ].Vector_3D_Type.X
          MovUPD Xmm1, [ RBx ].Vector_3D_Type.Z
          MovUPD Xmm2, [ RCx ].Vector_3D_Type.X
          MovUPD Xmm3, [ RCx ].Vector_3D_Type.Z
          CmpNEqPD Xmm0, Xmm2
          CmpNEqPD Xmm1, Xmm3
          MovMskPD ECx, Xmm0
          MovMskPD EBx, Xmm1
          Or ECx, EBx
          SetZ The_Result
        End [ 'RBx', 'RCx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Push EBx
          Push ECx
          Mov EBx, Vector1
          Mov ECx, Vector2
          Db $66, $0F, $10, $03       { MovUPD Xmm0,[EBx].Vector_3D_Type.X }
          Db $66, $0F, $10, $4B, 16   { MovUPD Xmm1,[EBx].Vector_3D_Type.Z }
          Db $66, $0F, $10, $11       { MovUPD Xmm2,[ECx].Vector_3D_Type.X }
          Db $66, $0F, $10, $59, 16   { MovUPD Xmm3,[ECx].Vector_3D_Type.Z }
          Db $66, $0F, $C2, $C2, $04  { CmpNEqPD Xmm0,Xmm2 }
          Db $66, $0F, $C2, $CB, $04  { CmpNEqPD Xmm1,Xmm3 }
          Db $66, $0F, $50, $C8       { MovMskPD ECx,Xmm0 }
          Db $66, $0F, $50, $D9       { MovMskPD EBx,Xmm1 }
          Or ECx, EBx
          SetZ The_Result
          Pop ECx
          Pop EBx
        End;
       {$Else}
        Asm
          Push EBx
          Push ECx
          Mov EBx, Vector1
          Mov ECx, Vector2
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EBx ].Vector_3D_Type.X
          MovUPD Xmm1, [ EBx ].Vector_3D_Type.Z
          MovUPD Xmm2, [ ECx ].Vector_3D_Type.X
          MovUPD Xmm3, [ ECx ].Vector_3D_Type.Z
          CmpNEqPD Xmm0, Xmm2
          CmpNEqPD Xmm1, Xmm3
          MovMskPD ECx, Xmm0
          MovMskPD EBx, Xmm1
         {$Else}
          Db $66, $0F, $10, $03       { MovUPD Xmm0,[EBx].Vector_3D_Type.X }
          Db $66, $0F, $10, $4B, 16   { MovUPD Xmm1,[EBx].Vector_3D_Type.Z }
          Db $66, $0F, $10, $11       { MovUPD Xmm2,[ECx].Vector_3D_Type.X }
          Db $66, $0F, $10, $59, 16   { MovUPD Xmm3,[ECx].Vector_3D_Type.Z }
          Db $66, $0F, $C2, $C2, $04  { CmpNEqPD Xmm0,Xmm2 }
          Db $66, $0F, $C2, $CB, $04  { CmpNEqPD Xmm1,Xmm3 }
          Db $66, $0F, $50, $C8       { MovMskPD ECx,Xmm0 }
          Db $66, $0F, $50, $D9       { MovMskPD EBx,Xmm1 }
         {$EndIF} {SSE}
          Or ECx, EBx
          SetZ The_Result
          Pop ECx
          Pop EBx
        End;
       {$EndIf} {SP}
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       { Set the return value }
        Same_SSE_Double := The_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, Title + ' finished, Result is', The_Result );
       {$EndIf}
      End;

   (* The double precision AVX version of Same *)  {AVX=1}
    Function Same_AVX_Double( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_AVX_Double';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Vector1
          Mov R9, Vector2
          VMovUPD Ymm0, [ R8 ]
          VMovUPD Ymm1, [ R9 ]
          VCmpNEqPD Ymm0, Ymm0, Ymm1
          VMovMskPD EAx, Ymm0
          Or EAx, EAx
          SetZ @Result
        End [ 'EAx', 'R8', 'R9', 'Ymm0', 'Ymm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Push ECx
          Mov ECx, Vector1
          Db $C5, $FD, $10, $01       { VMovUPD Ymm0,[ECx] }
          Mov ECx, Vector2
          Db $C5, $FD, $10, $09       { VMovUPD Ymm1,[ECx] }
          Db $C5, $FD, $C2, $D1, $04  { VCmpNEqPD Ymm2,Ymm0,Ymm1 }
          Mov The_Result, 1
          Db $C5, $FD, $50, $CA       { VMovMskPD ECx,Ymm2 }
          JECxZ !Over
          Mov The_Result, 0
          !Over:
          Pop ECx
        End;
       {$Else}
        Asm
          Push ECx
          Mov ECx, Vector1
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ ECx ]
          Mov ECx, Vector2
          VMovUPD Ymm1, [ ECx ]
          VCmpNEqPD Ymm2, Ymm0, Ymm1
          VMovMskPD ECx, Ymm2
         {$Else}
          Db $C5, $FD, $10, $01       { VMovUPD Ymm0,[ECx] }
          Mov ECx, Vector2
          Db $C5, $FD, $10, $09       { VMovUPD Ymm1,[ECx] }
          Db $C5, $FD, $C2, $D1, $04  { VCmpNEqPD Ymm2,Ymm0,Ymm1 }
          Db $C5, $FD, $50, $CA       { VMovMskPD ECx,Ymm2 }
         {$EndIf} {AVX}
          Or ECx, ECx
          SetZ The_Result
          Pop ECx
        End;
       {$EndIf} {SP}
        Same_AVX_Double := The_Result;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* the single precision Neon version of Same *)
    Function Same_Neon_Single( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_Neon_Single';
      Var
        The_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Vector1
          LdR R1, Vector2
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VLd1.32 Q1, [ R1 ]
          Mov R0, False
          VCmp.F32 S0, S4 (* Compare X values *)
          VMRS ApSR_nzcv, FPSCR
          BNE .LDone
          VCmp.F32 S1, S5 (* Compare Y values *)
          VMRS ApSR_nzcv, FPSCR
          BNE .LDone
          VCmp.F32 S2, S6 (* Compare Z values *)
          VMRS ApSR_nzcv, FPSCR
          BNE .LDone
          VCmp.F32 S3, S7 (* Compare W values *)
          VMRS ApSR_nzcv, FPSCR
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32 Q0,[R0] *)
          .Long 0xF4212A8F  (* VLd1.32 Q1,[R1] *)
          Mov R0, False
          .Long 0xEEB40A42  (* VCmp.F32 S0,S4 *)
          .Long 0xEEF1FA10  (* VMRS ApSR_nzcv,FPSCR *)
          BNE .LDone
          .Long 0xEEF40A62  (* VCmp.F32 S1,S5 *)
          .Long 0xEEF1FA10  (* VMRS ApSR_nzcv,FPSCR *)
          BNE .LDone
          .Long 0xEEB41A43  (* VCmp.F32 S2,S6 *)
          .Long 0xEEF1FA10  (* VMRS ApSR_nzcv,FPSCR *)
          BNE .LDone
          .Long 0xEEF41A63  (* VCmp.F32 S3,S7 *)
          .Long 0xEEF1FA10  (* VMRS ApSR_nzcv,FPSCR *)
         {$EndIf}
          MovEq R0, True
          .LDone:
          StRB R0, The_Result
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
        Same_Neon_Single := The_Result;
       {$Else}
       {$IfDef Arm64}
{$IfnDef Old}
{Unoptimized code}        {116%}
        Asm
          LdR X0, Vector1
          LdR X1, Vector2
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          LdP S6, S7, [ X1, Vector_3D_Type.Z ]
          Mov W0, False
          FCmp S0, S4
          B.NE .LDone
          FCmp S1, S5
          B.NE .LDone
          FCmp S2, S6
          B.NE .LDone
          FCmp S3, S7
          B.NE .LDone
          Mov W0, True
          .LDone:
          StRB W0, __Result
        End [ 'X0', 'X1', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
{$Else}
        Asm               {163%}
          LdR X0, Vector1
          LdR X1, Vector2
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          FCmEq V2.4S, V0.4S, V1.4S
          UMinV S0, V2.4S
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          .Long 0x4E21E402  (* FCmEq V2.4S,V0.4S,V1.4S *)
          .Long 0x6EB1A840  (* UMinV S0,V2.4S *)
         {$EndIf}
          UMov W0, S0
          Cmp W0, WZR
          CSet W0, NE
          StRB W0, __Result
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2' ];
{$EndIf}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* the double precision Neon version of Same *)
    Function Same_Neon_Double( Var Vector1, Vector2: Vector_3D_Type ): Boolean; Far;
      Const
        Title = 'Same_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector1
          LdR X1, Vector2
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D }, [ X1 ]
          FCmEq V0.2D, V0.2D, V2.2D    (* Mask ends up zero if the comparision fails *)
          FCmEq V1.2D, V1.2D, V3.2D
          And V0.16B, V0.16B, V1.16B   (* Combine register results together *)
          UMinV S0, V0.4S
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.2D,V3.2D},[X1] *)
          .Long 0x4E62E400  (* FCmEq V0.2D,V0.2D,V2.2D *)
          .Long 0x4E63E421  (* FCmEq V1.2D,V1.2D,V3.2D *)
          .Long 0x4E211C00  (* And V0.16B,V0.16B,V1.16B *)
          .Long 0x6EB1A800  (* UMinV S0,V0.4S *)
         {$EndIf} {Neon}
          UMov W0, S0
          Cmp W0, WZR
          CSet W0, NE
          StRB W0, __Result
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Cap.

    As previously defined.

***************************************)

   (* The normal version of Cap *)
    Procedure Cap_Normal( Var Vector, Limit: Vector_3D_Type );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cap_Normal starting' );
       {$EndIf}
        With Vector do
          Begin
            If X > Limit.X
              then
                X := Limit.X;
            If Y > Limit.Y
              then
                Y := Limit.Y;
            If Z > Limit.Z
              then
                Z := Limit.Z;
            If W > Limit.W
              then
                W := Limit.W;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Cap_Normal finished' );
       {$EndIf}
      End;

   (* the single precision version of Cap *)
    Procedure Cap_Single( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Limit
          MovUPS Xmm0, [ RAx ]
          Mov RAx, Vector
          MovUPS Xmm1, [ RAx ]
          MinPS Xmm0, Xmm1
          MovUPS [ RAx ], Xmm0
        End [ 'RAx', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EBx, Limit
          Mov EDx, Vector
          Fld dword ptr [ EBx ].Vector_3D_Type.X
          FLd dword ptr [ EDx ].Vector_3D_Type.X
          FComPP
          FStSW Ax
          SAhF
          JP !Over1
          JA !Over2
          !Over1:
          Jmp !Over3
          !Over2:
          FLd dword ptr [ EBx ].Vector_3D_Type.X
          FStP dword ptr [ EDx ].Vector_3D_Type.X
          !Over3:
          Fld dword ptr [ EBx ].Vector_3D_Type.Y
          FLd dword ptr [ EDx ].Vector_3D_Type.Y
          FComPP
          FStSW Ax
          SAhF
          JP !Over4
          JA !Over5
          !Over4:
          Jmp !Over6
          !Over5:
          FLd dword ptr [ EBx ].Vector_3D_Type.Y
          FStP dword ptr [ EDx ].Vector_3D_Type.Y
          !Over6:
          Fld dword ptr [ EBx ].Vector_3D_Type.Z
          FLd dword ptr [ EDx ].Vector_3D_Type.Z
          FComPP
          FStSW Ax
          SAhF
          JP !Over7
          JA !Over8
          !Over7:
          Jmp !Over9
          !Over8:
          FLd dword ptr [ EBx ].Vector_3D_Type.Z
          FStP dword ptr [ EDx ].Vector_3D_Type.Z
          !Over9:
          Fld dword ptr [ EBx ].Vector_3D_Type.W
          FLd dword ptr [ EDx ].Vector_3D_Type.W
          FComPP
          FStSW Ax
          SAhF
          JP !Over10
          JA !Over11
          !Over10:
          Jmp !Over12
          !Over11:
          FLd dword ptr [ EBx ].Vector_3D_Type.W
          FStP dword ptr [ EDx ].Vector_3D_Type.W
          !Over12:
          FWait
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Push EDx
          Mov EBx, Limit
          Mov EDx, Vector
         { If Vector.X > Limit.X then }
          FLd dword ptr [ EDx ].Vector_3D_Type.X
          FComP dword ptr [ EBx ].Vector_3D_Type.X
          FStSw Ax
          SAHF
          JP @Over1
          JA @Over2
          @Over1:
          Jmp @Over3
          @Over2:
         { Vector.X := Limit.X }
          FLd dword ptr [ EBx ].Vector_3D_Type.X
          FStP dword ptr [ EDx ].Vector_3D_Type.X
          @Over3:
         { If Vector.Y > Limit.Y then }
          FLd dword ptr [ EDx ].Vector_3D_Type.Y
          FComP dword ptr [ EBx ].Vector_3D_Type.Y
          FStSw Ax
          SAHF
          JP @Over4
          JA @Over5
          @Over4:
          Jmp @Over6
          @Over5:
         { Vector.Y := Limit.Y }
          FLd dword ptr [ EBx ].Vector_3D_Type.Y
          FStP dword ptr [ EDx ].Vector_3D_Type.Y
          @Over6:
         { If Vector.Z > Limit.Z then }
          FLd dword ptr [ EDx ].Vector_3D_Type.Z
          FComP dword ptr [ EBx ].Vector_3D_Type.Z
          FStSw Ax
          SAHF
          JP @Over7
          JA @Over8
          @Over7:
          Jmp @Over9
          @Over8:
         { Vector.Z := Limit.Z }
          FLd dword ptr [ EBx ].Vector_3D_Type.Z
          FStP dword ptr [ EDx ].Vector_3D_Type.Z
          @Over9:
         { If Vector.W > Limit.W then }
          FLd dword ptr [ EDx ].Vector_3D_Type.W
          FComP dword ptr [ EBx ].Vector_3D_Type.W
          FStSw Ax
          SAHF
          JP @Over10
          JA @Over11
          @Over10:
          Jmp @Over12
          @Over11:
         { Vector.W := Limit.W }
          FLd dword ptr [ EBx ].Vector_3D_Type.W
          FStP dword ptr [ EDx ].Vector_3D_Type.W
          @Over12:
          Pop EDx
          Pop EBx
          Pop EAx
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LEs Si, Limit
          LDs Di, Vector
         { If Vector.X > Limit.X then }
          Fld dword ptr [ Es:Si ].Vector_3D_Type.X
          FLd dword ptr [ Ds:Di ].Vector_3D_Type.X
          FComPP
          FStSw Ax
          SAHF
          JP @Over1
          JA @Over2
          @Over1:
          Jmp @Over3
          @Over2:
         { Vector.X := Limit.X }
          FLd dword ptr [ Es:Si ].Vector_3D_Type.X
          FStP dword ptr [ Ds:Di ].Vector_3D_Type.X
          @Over3:
         { If Vector.Y > Limit.Y then }
          Fld dword ptr [ Es:Si ].Vector_3D_Type.Y
          FLd dword ptr [ Ds:Di ].Vector_3D_Type.Y
          FComPP
          FStSw Ax
          SAHF
          JP @Over4
          JA @Over5
          @Over4:
          Jmp @Over6
          @Over5:
         { Vector.Y := Limit.Y }
          FLd dword ptr [ Es:Si ].Vector_3D_Type.Y
          FStP dword ptr [ Ds:Di ].Vector_3D_Type.Y
          @Over6:
         { If Vector.Z > Limit.Z then }
          Fld dword ptr [ Es:Si ].Vector_3D_Type.Z
          FLd dword ptr [ Ds:Di ].Vector_3D_Type.Z
          FComPP
          FStSw Ax
          SAHF
          JP @Over7
          JA @Over8
          @Over7:
          Jmp @Over9
          @Over8:
         { Vector.Z := Limit.Z }
          FLd dword ptr [ Es:Si ].Vector_3D_Type.Z
          FStP dword ptr [ Ds:Di ].Vector_3D_Type.Z
          @Over9:
         { If Vector.W > Limit.W then }
          Fld dword ptr [ Es:Si ].Vector_3D_Type.W
          FLd dword ptr [ Ds:Di ].Vector_3D_Type.W
          FComPP
          FStSw Ax
          SAHF
          JP @Over10
          JA @Over11
          @Over10:
          Jmp @Over12
          @Over11:
         { Vector.W := Limit.W }
          FLd dword ptr [ Es:Si ].Vector_3D_Type.W
          FStP dword ptr [ Ds:Di ].Vector_3D_Type.W
          @Over12:
          Pop DS
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Limit
          LdFS F4, [ R0, Vector_3D_Type.X ]
          LdFS F5, [ R0, Vector_3D_Type.Y ]
          LdFS F6, [ R0, Vector_3D_Type.Z ]
          LdFS F7, [ R0, Vector_3D_Type.W ]
          LdR R0, Vector
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R0, Vector_3D_Type.Y ]
          LdFS F2, [ R0, Vector_3D_Yype.Z ]
          LdFS F3, [ R0, Vector_3D_Yype.W ]
         (* If Vector.X > Limit.X then Vector.X := Limit.X *)
          CmF F0, F4
          StFGTS F4, [ R0, Vector_3D_Type.X ]
         (* If Vector.Y > Limit.Y then Vector.Y := Limit.Y *)
          CmF F1, F5
          StFGTS F5, [ R0, Vector_3D_Type.Y ]
         (* If Vector.Z > Limit.Z then Vector.Z := Limit.Z *)
          CmF F2, F6
          StFGTS F6, [ R0, Vector_3D_Type.Z ]
         (* If Vector.W > Limit.W then Vector.W := Limit.W *)
          CmF F3, F7
          StFGTS F7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Limit
          LdR R1, Vector
          FLdD D2, [ R0, Vector_3D_Type.X ]
          FLdD D3, [ R0, Vector_3D_Type.Z ]
          FLdD D0, [ R1, Vector_3D_Type.X ]
          FLdD D1, [ R1, Vector_3D_Type.Z ]
         (* If Vector.X > Limit.X then Vector.X := Limit.X *)
          FCmpS S0, S4
          FMStat
          FStSGt S4, [ R1, Vector_3D_Type.X ]
         (* If Vector.Y > Limit.Y then Vector.Y := Limit.Y *)
          FCmpS S1, S5
          FMStat
          FStSGt S5, [ R1, Vector_3D_Type.Y ]
         (* If Vector.Z > Limit.Z then Vector.Z := Limit.Z *)
          FCmpS S2, S6
          FMStat
          FStSGt S6, [ R1, Vector_3D_Type.Z ]
         (* If Vector.W > Limit.W then Vector.W := Limit.W *)
          FCmpS S3, S7
          FMStat
          FStSGt S7, [ R1, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Limit
          LdR X1, Vector
          LdP S4, S5, [ X0, Vector_3D_Type.X ]
          LdP S0, S1, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X1, Vector_3D_Type.Z ]
          LdP S6, S7, [ X0, Vector_3D_Type.Z ]
         (* If Vector.X > Limit.X then Vector.X := Limit.X *)
          FCmp S0, S4
          B.LE .LOver1
          StR S4, [ X1, Vector_3D_Type.X ]
          .LOver1:
         (* If Vector.Y > Limit.Y then Vector.Y := Limit.Y *)
          FCmp S1, S5
          B.LE .LOver2
          StR S5, [ X1, Vector_3D_Type.Y ]
          .LOver2:
         (* If Vector.Z > Limit.Z then Vector.Z := Limit.Z *)
          FCmp S2, S6
          B.LE .LOver3
          StR S6, [ X1, Vector_3D_Type.Z ]
          .LOver3:
         (* If Vector.W > Limit.W then Vector.W := Limit.W *)
          FCmp S3, S7
          B.LE .LOver4
          StR S7, [ X1, Vector_3D_Type.W ]
          .LOver4:
        End [ 'X0', 'X1', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
       {$Else}
        With Vector do
          Begin
            If X > Limit.X
              then
                X := Limit.X;
            If Y > Limit.Y
              then
                Y := Limit.Y;
            If Z > Limit.Z
              then
                Z := Limit.Z;
            If W > Limit.W
              then
                W := Limit.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision version of Cap *)
    Procedure Cap_Double( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Limit
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.Z
          Mov RAx, Vector
          MovUPD Xmm1, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ RAx ].Vector_3D_Type.Z
          MinPD Xmm0, Xmm1
          MinPD Xmm2, Xmm3
          MovUPD [ RAx ], Xmm0
          MovUPD [ RAx ].Vector_3D_Type.Z, Xmm2
        End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EBx, Limit
          Mov EDx, Vector
          Fld qword ptr [ EBx ].Vector_3D_Type.X
          FLd qword ptr [ EDx ].Vector_3D_Type.X
          FComPP
          FStSW Ax
          SAHF
          JP !Over1
          JA !Over2
          !Over1:
          Jmp !Over3
          !Over2:
          FLd qword ptr [ EBx ].Vector_3D_Type.X
          FStP qword ptr [ EDx ].Vector_3D_Type.X
          !Over3:
          Fld qword ptr [ EBx ].Vector_3D_Type.Y
          FLd qword ptr [ EDx ].Vector_3D_Type.Y
          FComPP
          FStSW Ax
          SAHF
          JP !Over4
          JA !Over5
          !Over4:
          Jmp !Over6
          !Over5:
          FLd qword ptr [ EBx ].Vector_3D_Type.Y
          FStP qword ptr [ EDx ].Vector_3D_Type.Y
          !Over6:
          Fld qword ptr [ EBx ].Vector_3D_Type.Z
          FLd qword ptr [ EDx ].Vector_3D_Type.Z
          FComPP
          FStSW Ax
          SAHF
          JP !Over7
          JA !Over8
          !Over7:
          Jmp !Over9
          !Over8:
          FLd qword ptr [ EBx ].Vector_3D_Type.Z
          FStP qword ptr [ EDx ].Vector_3D_Type.Z
          !Over9:
          Fld qword ptr [ EBx ].Vector_3D_Type.W
          FLd qword ptr [ EDx ].Vector_3D_Type.W
          FComPP
          FStSW Ax
          SAHF
          JP !Over10
          JA !Over11
          !Over10:
          Jmp !Over12
          !Over11:
          FLd qword ptr [ EBx ].Vector_3D_Type.W
          FStP qword ptr [ EDx ].Vector_3D_Type.W
          !Over12:
          FWait
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Push EDx
          Mov EBx, Limit
          Mov EDx, Vector
         { If Vector.X > Limit.X then }
          FLd qword ptr [ EDx ].Vector_3D_Type.X
          FComP qword ptr [ EBx ].Vector_3D_Type.X
          FStSw Ax
          SAHF
          JP @Over1
          JA @Over2
          @Over1:
          Jmp @Over3
          @Over2:
         { Vector.X := Limit.X }
          FLd qword ptr [ EBx ].Vector_3D_Type.X
          FStP qword ptr [ EDx ].Vector_3D_Type.X
          @Over3:
         { If Vector.Y > Limit.Y then }
          FLd qword ptr [ EDx ].Vector_3D_Type.Y
          FComP qword ptr [ EBx ].Vector_3D_Type.Y
          FStSw Ax
          SAHF
          JP @Over4
          JA @Over5
          @Over4:
          Jmp @Over6
          @Over5:
         { Vector.Y := Limit.Y }
          FLd qword ptr [ EBx ].Vector_3D_Type.Y
          FStP qword ptr [ EDx ].Vector_3D_Type.Y
          @Over6:
         { If Vector.Z > Limit.Z then }
          FLd qword ptr [ EDx ].Vector_3D_Type.Z
          FComP qword ptr [ EBx ].Vector_3D_Type.Z
          FStSw Ax
          SAHF
          JP @Over7
          JA @Over8
          @Over7:
          Jmp @Over9
          @Over8:
         { Vector.Z := Limit.Z }
          FLd qword ptr [ EBx ].Vector_3D_Type.Z
          FStP qword ptr [ EDx ].Vector_3D_Type.Z
          @Over9:
         { If Vector.W > Limit.W then }
          FLd qword ptr [ EDx ].Vector_3D_Type.W
          FComP qword ptr [ EBx ].Vector_3D_Type.W
          FStSw Ax
          SAHF
          JP @Over10
          JA @Over11
          @Over10:
          Jmp @Over12
          @Over11:
         { Vector.W := Limit.W }
          FLd qword ptr [ EBx ].Vector_3D_Type.W
          FStP qword ptr [ EDx ].Vector_3D_Type.W
          @Over12:
          Pop EDx
          Pop EBx
          Pop EAx
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LDs Si, Limit
          LEs Di, Vector
         { If Vector.X > Limit.X then }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
          FLd qword ptr [ Es:Di ].Vector_3D_Type.X
          FComPP
          FStSw Ax
          SAHF
          JP @Over1
          JA @Over2
          @Over1:
          Jmp @Over3
          @Over2:
         { Vector.X := Limit.X }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
          FStP qword ptr [ Es:Di ].Vector_3D_Type.X
          @Over3:
         { If Vector.Y > Limit.Y then }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
          FLd qword ptr [ Es:Di ].Vector_3D_Type.Y
          FComPP
          FStSw Ax
          SAHF
          JP @Over4
          JA @Over5
          @Over4:
          Jmp @Over6
          @Over5:
         { Vector.Y := Limit.Y }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
          FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
          @Over6:
         { If Vector.Z > Limit.Z then }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
          FLd qword ptr [ Es:Di ].Vector_3D_Type.Z
          FComPP
          FStSw Ax
          SAHF
          JP @Over7
          JA @Over8
          @Over7:
          Jmp @Over9
          @Over8:
         { Vector.Z := Limit.Z }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
          FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
          @Over9:
         { If Vector.W > Limit.W then }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.W
          FLd qword ptr [ Es:Di ].Vector_3D_Type.W
          FComPP
          FStSw Ax
          SAHF
          JP @Over10
          JA @Over11
          @Over10:
          Jmp @Over12
          @Over11:
         { Vector.W := Limit.W }
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.W
          FStP qword ptr [ Es:Di ].Vector_3D_Type.W
          @Over12:
          Pop Ds
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, Limit
          LdFD F4, [ R0, Vector_3D_Type.X ]
          LdFD F5, [ R0, Vector_3D_Type.Y ]
          LdFD F6, [ R0, Vector_3D_Type.Z ]
          LdFD F7, [ R0, Vector_3D_Type.W ]
          LdR R0, Vector
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R0, Vector_3D_Type.Y ]
          LdFD F2, [ R0, Vector_3D_Yype.Z ]
          LdFD F3, [ R0, Vector_3D_Yype.W ]
         (* If Vector.X > Limit.X then Vector.X := Limit.X *)
          CmF F0, F4
          StFGTD F4, [ R0, Vector_3D_Type.X ]
         (* If Vector.Y > Limit.Y then Vector.Y := Limit.Y *)
          CmF F1, F5
          StFGTD F5, [ R0, Vector_3D_Type.Y ]
         (* If Vector.Z > Limit.Z then Vector.Z := Limit.Z *)
          CmF F2, F6
          StFGTD F6, [ R0, Vector_3D_Type.Z ]
         (* If Vector.W > Limit.W then Vector.W := Limit.W *)
          CmF F3, F7
          StFGTD F7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'F0', 'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Limit
          LdR R1, Vector
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FLdD D0, [ R1, Vector_3D_Type.X ]
          FLdD D1, [ R1, Vector_3D_Type.Y ]
          FLdD D2, [ R1, Vector_3D_Type.Z ]
          FLdD D3, [ R1, Vector_3D_Type.W ]
         (* If Vector.X > Limit.X then Vector.X := Limit.X *)
          FCmpD D0, D4
          FMStat
          FStDGt D4, [ R1, Vector_3D_Type.X ]
         (* If Vector.Y > Limit.Y then Vector.Y := Limit.Y *)
          FCmpD D1, D5
          FMStat
          FStDGt D5, [ R1, Vector_3D_Type.Y ]
         (* If Vector.Z > Limit.Z then Vector.Z := Limit.Z *)
          FCmpD D2, D6
          FMStat
          FStDGt D6, [ R1, Vector_3D_Type.Z ]
         (* If Vector.W > Limit.W then Vector.W := Limit.W *)
          FCmpD D3, D7
          FMStat
          FStDGt D7, [ R1, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Limit
          LdR X1, Vector
          LdP D4, D5, [ X0, Vector_3D_Type.X ]
          LdP D0, D1, [ X1, Vector_3D_Type.X ]
          LdP D2, D3, [ X1, Vector_3D_Type.Z ]
          LdP D6, D7, [ X0, Vector_3D_Type.Z ]
         (* If Vector.X > Limit.X then Vector.X := Limit.X *)
          FCmp D0, D4
          B.LE .LOver1
          StR D4, [ X1 ]
          .LOver1:
         (* If Vector.Y > Limit.Y then Vector.Y := Limit.Y *)
          FCmp D1, D5
          B.LE .LOver2
          StR D5, [ X1, #8 ]
          .LOver2:
         (* If Vector.Z > Limit.Z then Vector.Z := Limit.Z *)
          FCmp D2, D6
          B.LE .LOver3
          StR D6, [ X1, #16 ]
          .LOver3:
         (* If Vector.W > Limit.W then Vector.W := Limit.W *)
          FCmp D3, D7
          B.LE .LOver4
          StR D7, [ X1, #24 ]
          .LOver4:
        End [ 'X0', 'X1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        With Vector do
          Begin
            If X > Limit.X
              then
                X := Limit.X;
            If Y > Limit.Y
              then
                Y := Limit.Y;
            If Z > Limit.Z
              then
                Z := Limit.Z;
            If W > Limit.W
              then
                W := Limit.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The extended precision version of Cap *)
    Procedure Cap_Extended( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_Extended';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RBx, Limit
          Mov RDx, Vector
         { If Vector.X > Limit.X then }
          Fld tbyte ptr [ RBx ].Vector_3D_Type.X
          FLd tbyte ptr [ RDx ].Vector_3D_Type.X
          FComPP
          FStSw Ax
          SAHF
          JP @Over1
          JA @Over2
          @Over1:
          Jmp @Over3
          @Over2:
         { Vector.X := Limit.X }
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FStP tbyte ptr [ RDx ].Vector_3D_Type.X
          @Over3:
         { If Vector.Y > Limit.Y then }
          Fld tbyte ptr [ RBx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RDx ].Vector_3D_Type.Y
          FComPP
          FStSw Ax
          SAHF
          JP @Over4
          JA @Over5
          @Over4:
          Jmp @Over6
          @Over5:
         { Vector.Y := Limit.Y }
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FStP tbyte ptr [ RDx ].Vector_3D_Type.Y
          @Over6:
         { If Vector.Z > Limit.Z then }
          Fld tbyte ptr [ RBx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RDx ].Vector_3D_Type.Z
          FComPP
          FStSw Ax
          SAHF
          JP @Over7
          JA @Over8
          @Over7:
          Jmp @Over9
          @Over8:
         { Vector.Z := Limit.Z }
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FStP tbyte ptr [ RDx ].Vector_3D_Type.Z
          @Over9:
         { If Vector.W > Limit.W then }
          Fld tbyte ptr [ RBx ].Vector_3D_Type.W
          FLd tbyte ptr [ RDx ].Vector_3D_Type.W
          FComPP
          FStSw Ax
          SAHF
          JP @Over10
          JA @Over11
          @Over10:
          Jmp @Over12
          @Over11:
         { Vector.W := Limit.W }
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FStP tbyte ptr [ RDx ].Vector_3D_Type.W
          @Over12:
          FWait
        End [ 'RAx', 'RBx', 'RDx', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EBx, Limit
          Mov EDx, Vector
          Fld tbyte ptr [ EBx ].Vector_3D_Type.X
          FLd tbyte ptr [ EDx ].Vector_3D_Type.X
          FComPP
          FStSW Ax
          SAhF
          JP !Over1
          JA !Over2
          !Over1:
          Jmp !Over3
          !Over2:
          FLd tbyte ptr [ EBx ].Vector_3D_Type.X
          FStP tbyte ptr [ EDx ].Vector_3D_Type.X
          !Over3:
          Fld tbyte ptr [ EBx ].Vector_3D_Type.Y
          FLd tbyte ptr [ EDx ].Vector_3D_Type.Y
          FComPP
          FStSW Ax
          SAhF
          JP !Over4
          JA !Over5
          !Over4:
          Jmp !Over6
          !Over5:
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Y
          FStP tbyte ptr [ EDx ].Vector_3D_Type.Y
          !Over6:
          Fld tbyte ptr [ EBx ].Vector_3D_Type.Z
          FLd tbyte ptr [ EDx ].Vector_3D_Type.Z
          FComPP
          FStSW Ax
          SAHF
          JP !Over7
          JA !Over8
          !Over7:
          Jmp !Over9
          !Over8:
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Z
          FStP tbyte ptr [ EDx ].Vector_3D_Type.Z
          !Over9:
          Fld tbyte ptr [ EBx ].Vector_3D_Type.W
          FLd tbyte ptr [ EDx ].Vector_3D_Type.W
          FComPP
          FStSW Ax
          SAHF
          JP !Over10
          JA !Over11
          !Over10:
          Jmp !Over12
          !Over11:
          FLd tbyte ptr [ EBx ].Vector_3D_Type.W
          FStP tbyte ptr [ EDx ].Vector_3D_Type.W
          !Over12:
          FWait
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Push EDx
          Mov EBx, Limit
          Mov EDx, Vector
         { If Vector.X > Limit.X then }
          Fld tbyte ptr [ EBx ].Vector_3D_Type.X
          FLd tbyte ptr [ EDx ].Vector_3D_Type.X
          FComPP
          FStSw Ax
          SAHF
          JP @Over1
          JA @Over2
          @Over1:
          Jmp @Over3
          @Over2:
         { Vector.X := Limit.X }
          FLd tbyte ptr [ EBx ].Vector_3D_Type.X
          FStP tbyte ptr [ EDx ].Vector_3D_Type.X
          @Over3:
         { If Vector.Y > Limit.Y then }
          Fld tbyte ptr [ EBx ].Vector_3D_Type.Y
          FLd tbyte ptr [ EDx ].Vector_3D_Type.Y
          FComPP
          FStSw Ax
          SAHF
          JP @Over4
          JA @Over5
          @Over4:
          Jmp @Over6
          @Over5:
         { Vector.Y := Limit.Y }
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Y
          FStP tbyte ptr [ EDx ].Vector_3D_Type.Y
          @Over6:
         { If Vector.Z > Limit.Z then }
          Fld tbyte ptr [ EBx ].Vector_3D_Type.Z
          FLd tbyte ptr [ EDx ].Vector_3D_Type.Z
          FComPP
          FStSw Ax
          SAHF
          JP @Over7
          JA @Over8
          @Over7:
          Jmp @Over9
          @Over8:
         { Vector.Z := Limit.Z }
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Z
          FStP tbyte ptr [ EDx ].Vector_3D_Type.Z
          @Over9:
         { If Vector.W > Limit.W then }
          Fld tbyte ptr [ EBx ].Vector_3D_Type.W
          FLd tbyte ptr [ EDx ].Vector_3D_Type.W
          FComPP
          FStSw Ax
          SAHF
          JP @Over10
          JA @Over11
          @Over10:
          Jmp @Over12
          @Over11:
         { Vector.W := Limit.W }
          FLd tbyte ptr [ EBx ].Vector_3D_Type.W
          FStP tbyte ptr [ EDx ].Vector_3D_Type.W
          @Over12:
          Pop EDx
          Pop EBx
          Pop EAx
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LDs Si, Limit
          LEs Di, Vector
         { If Vector.X > Limit.X then }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
          FComPP
          FStSw Ax
          SAHF
          JP @Over1
          JA @Over2
          @Over1:
          Jmp @Over3
          @Over2:
         { Vector.X := Limit.X }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
          @Over3:
         { If Vector.Y > Limit.Y then }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
          FComPP
          FStSw Ax
          SAHF
          JP @Over4
          JA @Over5
          @Over4:
          Jmp @Over6
          @Over5:
         { Vector.Y := Limit.Y }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
          @Over6:
         { If Vector.Z > Limit.Z then }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
          FComPP
          FStSw Ax
          SAHF
          JP @Over7
          JA @Over8
          @Over7:
          Jmp @Over9
          @Over8:
         { Vector.Z := Limit.Z }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
          @Over9:
         { If Vector.W > Limit.W then }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.W
          FComPP
          FStSw Ax
          SAHF
          JP @Over10
          JA @Over11
          @Over10:
          Jmp @Over12
          @Over11:
         { Vector.W := Limit.W }
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
          @Over12:
          Pop Ds
          FWait
        End;
       {$Else}
        With Vector do
          Begin
            If X > Limit.X
              then
                X := Limit.X;
            If Y > Limit.Y
              then
                Y := Limit.Y;
            If Z > Limit.Z
              then
                Z := Limit.Z;
            If W > Limit.W
              then
                W := Limit.W;
          End;
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* the single precision SSE version of Cap *)  {SSE=1}
    Procedure Cap_SSE_Single( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Limit
          Mov R9, Vector
          MovUPS Xmm0, [ R8 ]
          MovUPS Xmm1, [ R9 ]
          MinPS Xmm0, Xmm1
          MovUPS [ R9 ], Xmm0
        End [ 'R8', 'R9', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Limit
         {$IfDef KnowSSE }
          MovUPS Xmm0, [ EAx ]
          Mov EAx, Vector
          MovUPS Xmm1, [ EAx ]
          MinPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          Db $0F, $10, $0   { MovUPS Xmm0,[EAx] }
          Mov EAx, Vector
          Db $0F, $10, $08  { MovUPS Xmm1,[EAx] }
          Db $0F, $5D, $C1  { MinPS Xmm0,Xmm1 }
          Db $0F, $11, $00  { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision SSE version of Cap *)  {SSE=2}
    Procedure Cap_SSE_Double( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Limit
          Mov R8, Vector
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ R8 ].Vector_3D_Type.X
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.Z
          MovUPD Xmm3, [ R8 ].Vector_3D_Type.Z
          MinPD Xmm0, Xmm1
          MinPD Xmm2, Xmm3
          MovUPD [ R8 ].Vector_3D_Type.X, Xmm0
          MovUPD [ R8 ].Vector_3D_Type.Z, Xmm2
        End [ 'RAx', 'R8', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Limit
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm2, [ EAx ].Vector_3D_Type.Z
          Mov EAx, Vector
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ EAx ].Vector_3D_Type.Z
          MinPD Xmm0, Xmm1
          MinPD Xmm2, Xmm3
          MovUPD [ EAx ].Vector_3D_Type.X, Xmm0
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm2
         {$Else}
          Db $66, $0F, $10, $0       { MovUPD Xmm0,[EAx].Vector_3D_Type.X }
          Db $66, $0F, $10, $50, 16  { MovUPD Xmm2,[EAx].Vector_3D_Type.Z }
          Mov EAx, Vector
          Db $66, $0F, $10, $08      { MovUPD Xmm1,[EAx].Vector_3D_Type.X }
          Db $66, $0F, $10, $58, 16  { MovUPD Xmm3,[EAx].Vector_3D_Type.Z }
          Db $66, $0F, $5D, $C1      { MinPD Xmm0,Xmm1 }
          Db $66, $0F, $5D, $D3      { MinPD Xmm2,Xmm3 }
          Db $66, $0F, $11, $00      { MovUPD [EAx].Vector_3D_Type.X,Xmm0 }
          Db $66, $0F, $11, $50, 16  { MovUPD [EAx].Vector_3D_Type.Z,Xmm2 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision AVX version of Cap *)  {AVX=1}
    Procedure Cap_AVX_Double( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Limit
          Mov R8, Vector
          VMovUPD Ymm0, [ RAx ]
          VMovUPD Ymm1, [ R8 ]
          VMinPD Ymm0, Ymm1, Ymm0
          VMovUPD [ R8 ], Ymm0
        End [ 'RAx', 'R8', 'Ymm0', 'Ymm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Limit
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, Vector
          VMovUPD Ymm1, [ EAx ]
          VMinPD Ymm0, Ymm1, Ymm0
          VMovUPD [ EAx ], Ymm0
         {$Else}
          Db $C5, $FD, $10, $00  { VMovUPD Ymm0,[EAx] }
          Mov EAx, Vector
          Db $C5, $FD, $10, $08  { VMovUPD Ymm1,[EAx] }
          Db $C5, $F5, $5D, $C0  { VMinPD Ymm0,Ymm1,Ymm0 }
          Db $C5, $FD, $11, $00  { VMovUPD [EAx],Ymm0 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* the single precision Neon version of Cap *)
    Procedure Cap_Neon_Single( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Limit
          LdR R1, Vector
         {$IfDef Neon}
          VLd1.32 Q1, [ R0 ]
          VLd1.32 Q0, [ R1 ]
          VMin.F32 Q0, Q0, Q1
          VSt1.32 Q0, [ R1 ]
         {$Else}
         .Long 0xF4202A8F  (* VLd1.32 Q1,[R0] *)
         .Long 0xF4210A8F  (* VLd1.32 Q0,[R1] *)
         .Long 0xF2200F42  (* VMin.F32 Q0,Q0,Q1 *)
         .Long 0xF4010A8F  (* VSt1.32 Q0,[R1] *)
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Limit
          LdR X1, Vector
         {$IfDef Neon}
          Ld1 { V1.4S }, [ X0 ]
          Ld1 { V0.4S }, [ X1 ]
          FMin V0.4S, V0.4S, V1.4S
          St1 { V0.4S }, [ X1 ]
         {$Else}
          .Long 0x4C407801  (* Ld1 {V1.4S},[X0] *)
          .Long 0x4C407820  (* Ld1 {V0.4S},[X1] *)
          .Long 0x4EA1F400  (* FMin V0.4S,V0.4S,V1.4S *)
          .Long 0x4C007820  (* St1 {V0.4S},[X1] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* the double precision Neon version of Cap *)
    Procedure Cap_Neon_Double( Var Vector, Limit: Vector_3D_Type ); Far;
      Const
        Title = 'Cap_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Limit
          LdR X1, Vector
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D }, [ X1 ]
          FMin V0.2D, V0.2D, V2.2D
          FMin V1.2D, V1.2D, V3.2D
          St1 { V0.2D, V1.2D }, [ X1 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.2D,V3.2D},[X1] *)
          .Long 0x4EE2F400  (* FMin V0.2D,V0.2D,V2.2D *)
          .Long 0x4EE3F421  (* FMin V1.2D,V1.2D,V3.2D *)
          .Long 0x4C00AC20  (* St1 {V0.2D,V1.2D},[X1] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{------------------------------------------------------------------------------}

(************************************************

  Procedures:  Multiply.

    As previously defined.

************************************************)

    Procedure Multiply_Normal( Var A, B, Result: Vector_3D_Type );
      Const
        Title = 'Multiply_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Result do
          Begin
            X := A.X * B.X;
            Y := A.Y * B.Y;
            Z := A.Z * B.Z;
            W := A.W * B.W;
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Multiply *)
    Procedure Multiply_Single( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov R8, B
          Mov R9, Result
          MovUPS Xmm0, [ RAx ]
          MovUPS Xmm1, [ R8 ]
          MulPS Xmm0, Xmm1
          MovUPS [ R9 ], Xmm0
        End [ 'RAx', 'R8', 'R9', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov EAx, A
          Mov EBx, B
          Mov EDi, Result
         { Result.X := A.X * B.X }
          FLd dword ptr [ EAx ].Vector_3D_Type.X
          FLd dword ptr [ EBx ].Vector_3D_Type.X
          FMulP
          FStP dword ptr [ EDi ].Vector_3D_Type.X
         { Result.Y := A.Y * B.Y }
          FLd dword ptr [ EAx ].Vector_3D_Type.Y
          FLd dword ptr [ EBx ].Vector_3D_Type.Y
          FMulP
          FStP dword ptr [ EDi ].Vector_3D_Type.Y
         { Result.Z := A.Z * B.Z }
          FLd dword ptr [ EAx ].Vector_3D_Type.Z
          FLd dword ptr [ EBx ].Vector_3D_Type.Z
          FMulP
          FStP dword ptr [ EDi ].Vector_3D_Type.Z
         { Result.W := A.W * B.W }
          FLd dword ptr [ EAx ].Vector_3D_Type.W
          FLd dword ptr [ EBx ].Vector_3D_Type.W
          FMulP
          FStP dword ptr [ EDi ].Vector_3D_Type.W
          Pop EDi
          Pop EBx
          Pop EAx
          FWait
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov EAx, A
          Mov EBx, B
          Mov EDi, Result
         { Result.X := A.X * B.X }
          FLd dword ptr [ EAx ].Vector_3D_Type.X
          FMul dword ptr [ EBx ].Vector_3D_Type.X
          FStP dword ptr [ EDi ].Vector_3D_Type.X
         { Result.Y := A.Y * B.Y }
          FLd dword ptr [ EAx ].Vector_3D_Type.Y
          FMul dword ptr [ EBx ].Vector_3D_Type.Y
          FStP dword ptr [ EDi ].Vector_3D_Type.Y
         { Result.Z := A.Z * B.Z }
          FLd dword ptr [ EAx ].Vector_3D_Type.Z
          FMul dword ptr [ EBx ].Vector_3D_Type.Z
          FStP dword ptr [ EDi ].Vector_3D_Type.Z
         { Result.W := A.W * B.W }
          FLd dword ptr [ EAx ].Vector_3D_Type.W
          FMul dword ptr [ EBx ].Vector_3D_Type.W
          FStP dword ptr [ EDi ].Vector_3D_Type.W
          Pop EDi
          Pop EBx
          Pop EAx
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LDs Si, A
          LEs Di, B
          FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
          FMul dword ptr [ Es:Di ].Vector_3D_Type.X
          FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
          FMul dword ptr [ Es:Di ].Vector_3D_Type.Y
          FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
          FMul dword ptr [ Es:Di ].Vector_3D_Type.Z
          FLd dword ptr [ Ds:Si ].Vector_3D_Type.W
          FMul dword ptr [ Es:Di ].Vector_3D_Type.W
          LEs Di, Result
          Pop Ds
          FStP dword ptr [ Es:Di ].Vector_3D_Type.W
          FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
          FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
          FStP dword ptr [ Es:Di ].Vector_3D_Type.X
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, Result
          LdFS F0, [ R0, Vector_3D_Type.X ]
          LdFS F1, [ R1, Vector_3D_Type.X ]
          MuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Y ]
          LdFS F1, [ R1, Vector_3D_Type.Y ]
          StFS F2, [ R2, Vector_3D_Type.X ]
          MuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.Z ]
          LdFS F1, [ R1, Vector_3D_Type.Z ]
          StFS F2, [ R2, Vector_3D_Type.Y ]
          MuFS F2, F0, F1
          LdFS F0, [ R0, Vector_3D_Type.W ]
          LdFS F1, [ R1, Vector_3D_Type.W ]
          StFS F2, [ R2, Vector_3D_Type.Z ]
          MuFS F2, F0, F1
          StFS F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          FLdD D2, [ R1, Vector_3D_Type.X ]
          FLdD D3, [ R1, Vector_3D_Type.Z ]
          LdR R0, Result
          FMulS S0, S0, S4
          FMulS S1, S1, S5
          FMulS S2, S2, S6
          FMulS S3, S3, S7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X2, Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          LdP S6, S7, [ X1, Vector_3D_Type.Z ]
          FMul S0, S0, S4
          FMul S1, S1, S5
          FMul S2, S2, S6
          FMul S3, S3, S7
          StP S0, S1, [ X2, Vector_3D_Type.X ]
          StP S2, S3, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
       {$Else}
        With Result do
          Begin
            X := A.X * B.X;
            Y := A.Y * B.Y;
            Z := A.Z * B.Z;
            W := A.W * B.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision version of Multiply *)
    Procedure Multiply_Double( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov R8, B
          Mov R9, Result
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ R8 ].Vector_3D_Type.X
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.Z
          MovUPD Xmm3, [ R8 ].Vector_3D_Type.Z
          MulPD Xmm0, Xmm1
          MulPD Xmm2, Xmm3
          MovUPD [ R9 ].Vector_3D_Type.X, Xmm0
          MovUPD [ R9 ].Vector_3D_Type.Z, Xmm2
        End [ 'RAx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov EAx, A
          Mov EBx, B
          Mov EDi, Result
         { Result.X := A.X * B.X }
          FLd qword ptr [ EAx ].Vector_3D_Type.X
          FLd qword ptr [ EBx ].Vector_3D_Type.X
          FMulP
          FStP qword ptr [ EDi ].Vector_3D_Type.X
         { Result.Y := A.Y * B.Y }
          FLd qword ptr [ EAx ].Vector_3D_Type.Y
          FLd qword ptr [ EBx ].Vector_3D_Type.Y
          FMulP
          FStP qword ptr [ EDi ].Vector_3D_Type.Y
         { Result.Z := A.Z * B.Z }
          FLd qword ptr [ EAx ].Vector_3D_Type.Z
          FLd qword ptr [ EBx ].Vector_3D_Type.Z
          FMulP
          FStP qword ptr [ EDi ].Vector_3D_Type.Z
         { Result.W := A.W * B.W }
          FLd qword ptr [ EAx ].Vector_3D_Type.W
          FLd qword ptr [ EBx ].Vector_3D_Type.W
          FMulP
          FStP qword ptr [ EDi ].Vector_3D_Type.W
          Pop EDi
          Pop EBx
          Pop EAx
          FWait
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov EAx, A
          Mov EBx, B
          Mov EDi, Result
         { Result.X := A.X * B.X }
          FLd qword ptr [ EAx ].Vector_3D_Type.X
          FMul qword ptr [ EBx ].Vector_3D_Type.X
          FStP qword ptr [ EDi ].Vector_3D_Type.X
         { Result.Y := A.Y * B.Y }
          FLd qword ptr [ EAx ].Vector_3D_Type.Y
          FMul qword ptr [ EBx ].Vector_3D_Type.Y
          FStP qword ptr [ EDi ].Vector_3D_Type.Y
         { Result.Z := A.Z * B.Z }
          FLd qword ptr [ EAx ].Vector_3D_Type.Z
          FMul qword ptr [ EBx ].Vector_3D_Type.Z
          FStP qword ptr [ EDi ].Vector_3D_Type.Z
         { Result.W := A.W * B.W }
          FLd qword ptr [ EAx ].Vector_3D_Type.W
          FMul qword ptr [ EBx ].Vector_3D_Type.W
          FStP qword ptr [ EDi ].Vector_3D_Type.W
          Pop EDi
          Pop EBx
          Pop EAx
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LDs Si, A
          LEs Di, B
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
          FMul qword ptr [ Es:Di ].Vector_3D_Type.X
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
          FMul qword ptr [ Es:Di ].Vector_3D_Type.Y
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
          FMul qword ptr [ Es:Di ].Vector_3D_Type.Z
          FLd qword ptr [ Ds:Si ].Vector_3D_Type.W
          FMul qword ptr [ Es:Di ].Vector_3D_Type.W
          LEs Di, Result
          Pop Ds
          FStP qword ptr [ Es:Di ].Vector_3D_Type.W
          FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
          FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
          FStP qword ptr [ Es:Di ].Vector_3D_Type.X
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R0, A
          LdR R1, B
          LdR R2, Result
          LdFD F0, [ R0, Vector_3D_Type.X ]
          LdFD F1, [ R1, Vector_3D_Type.X ]
          MuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Y ]
          LdFD F1, [ R1, Vector_3D_Type.Y ]
          StFD F2, [ R2, Vector_3D_Type.X ]
          MuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.Z ]
          LdFD F1, [ R1, Vector_3D_Type.Z ]
          StFD F2, [ R2, Vector_3D_Type.Y ]
          MuFD F2, F0, F1
          LdFD F0, [ R0, Vector_3D_Type.W ]
          LdFD F1, [ R1, Vector_3D_Type.W ]
          StFD F2, [ R2, Vector_3D_Type.Z ]
          MuFD F2, F0, F1
          StFD F2, [ R2, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, A
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          LdR R0, B
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          LdR R0, Result
          FMulD D0, D0, D4
          FMulD D1, D1, D5
          FMulD D2, D2, D6
          FMulD D3, D3, D7
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Y ]
          FStD D2, [ R0, Vector_3D_Type.Z ]
          FStD D3, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
          LdR X2, Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D4, D5, [ X1, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          LdP D6, D7, [ X1, Vector_3D_Type.Z ]
          FMul D0, D0, D4
          FMul D1, D1, D5
          FMul D2, D2, D6
          FMul D3, D3, D7
          StP D0, D1, [ X2, Vector_3D_Type.X ]
          StP D2, D3, [ X2, Vector_3D_Type.Z ]
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        With Result do
          Begin
            X := A.X * B.X;
            Y := A.Y * B.Y;
            Z := A.Z * B.Z;
            W := A.W * B.W;
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The extended precision version of Multiply *)
    Procedure Multiply_Extended( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_Extended';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov RBx, B
          Mov RDx, Result
         { Result.X := A.X * B.X }
          FLd tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FMulP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.X
         { Result.Y := A.Y * B.Y }
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FMulP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.Y
         { Result.Z := A.Z * B.Z }
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FMulP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.Z
         { Result.W := A.W * B.W }
          FLd tbyte ptr [ RAx ].Vector_3D_Type.W
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FMulP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.W
          FWait
        End [ 'RAx', 'RBx', 'RDx', 'St(0)', 'St(1)', 'St(2)' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Push EBx
          Push EDi
          Mov EAx, A
          Mov EBx, B
          Mov EDi, Result
         { Result.X := A.X * B.X }
          FLd tbyte ptr [ EAx ].Vector_3D_Type.X
          FLd tbyte ptr [ EBx ].Vector_3D_Type.X
          FMulP
          FStP tbyte ptr [ EDi ].Vector_3D_Type.X
         { Result.Y := A.Y * B.Y }
          FLd tbyte ptr [ EAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Y
          FMulP
          FStP tbyte ptr [ EDi ].Vector_3D_Type.Y
         { Result.Z := A.Z * B.Z }
          FLd tbyte ptr [ EAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ EBx ].Vector_3D_Type.Z
          FMulP
          FStP tbyte ptr [ EDi ].Vector_3D_Type.Z
         { Result.W := A.W * B.W }
          FLd tbyte ptr [ EAx ].Vector_3D_Type.W
          FLd tbyte ptr [ EBx ].Vector_3D_Type.W
          FMulP
          FStP tbyte ptr [ EDi ].Vector_3D_Type.W
          Pop EDi
          Pop EBx
          Pop EAx
          FWait
        End;
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LDs Si, A
          LEs Di, B
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
          FMulP
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
          FMulP
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
          FMulP
          FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
          FLd tbyte ptr [ Es:Di ].Vector_3D_Type.W
          FMulP
          LEs Di, Result
          Pop Ds
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
          FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
          FWait
        End;
       {$Else}
        With Result do
          Begin
            X := A.X * B.X;
            Y := A.Y * B.Y;
            Z := A.Z * B.Z;
            W := A.W * B.W;
          End;
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision SSE version of Multiply *)  {SSE=1}
    Procedure Multiply_SSE_Single( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, A
          Mov R9, B
          MovUPS Xmm0, [ R8 ]
          MovUPS Xmm1, [ R9 ]
          Mov R10, Result
          MulPS Xmm0, Xmm1
          MovUPS [ R10 ], Xmm0
        End [ 'R8', 'R9', 'R10', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ EAx ]
          Mov EAx, B
          MovUPS Xmm1, [ EAx ]
          Mov EAx, Result
          MulPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          Db $0F, $10, $00  { MovUPS Xmm0, [ EAx ] }
          Mov EAx, B
          Db $0F, $10, $08  { MovUPS Xmm1, [ EAx ] }
          Mov EAx, Result
          Db $0F, $59, $C1  { MulPS Xmm0, Xmm1 }
          Db $0F, $11, $00  { MovUPS [ EAx ], Xmm0 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision SSE version of Multiply *)  {SSE=2}
    Procedure Multiply_SSE_Double( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, A
          Mov R8, B
          Mov R9, Result
          MovUPD Xmm0, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm1, [ R8 ].Vector_3D_Type.X
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.Z
          MovUPD Xmm3, [ R8 ].Vector_3D_Type.Z
          MulPD Xmm0, Xmm1
          MulPD Xmm2, Xmm3
          MovUPD [ R9 ], Xmm0
          MovUPD [ R9 ].Vector_3D_Type.Z, Xmm2
        End [ 'RAx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm2, [ EAx ].Vector_3D_Type.Z
          Mov EAx, B
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm3, [ EAx ].Vector_3D_Type.Z
          Mov EAx, Result
          MulPD Xmm0, Xmm1
          MulPD Xmm2, Xmm3
          MovUPD [ EAx ], Xmm0
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm2
         {$Else}
          Db $66, $0F, $10, $00      { MovUPD Xmm0,[EAx] }
          Db $66, $0F, $10, $50, 16  { MovUPD Xmm2,[EAx].Vector_3D_Type.Z }
          Mov EAx, B
          Db $66, $0F, $10, $08      { MovUPD Xmm1,[EAx] }
          Db $66, $0F, $10, $58, 16  { MovUPD Xmm3,[EAx].Vector_3D_Type.Z }
          Mov EAx, Result
          Db $66, $0F, $59, $C1      { MulPD Xmm0,Xmm1 }
          Db $66, $0F, $59, $D3      { MulPD Xmm2,Xmm3 }
          Db $66, $0F, $11, $00      { MovUPD [EAx],Xmm0 }
          Db $66, $0F, $11, $50, 16  { MovUPD [EAx].Vector_3D_Type.Z,Xmm2 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision AVX version of Multiply *)  {AVX=1}
    Procedure Multiply_AVX_Double( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, A
          Mov R9, B
          VMovUPD Ymm0, [ R8 ]
          VMovUPD Ymm1, [ R9 ]
          Mov R8, Result
          VMulPD Ymm0, Ymm0, Ymm1
          VMovUPD [ R8 ], Ymm0
        End [ 'R8', 'R9', 'Ymm0', 'Ymm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, A
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, B
          VMovUPD Ymm1, [ EAx ]
          Mov EAx, Result
          VMulPD Ymm0, Ymm1, Ymm0
          VMovUPD [ EAx ], Ymm0
         {$Else}
          Db $C5, $FD, $10, $00  { VMovUPD Ymm0,[EAx] }
          Mov EAx, B
          Db $C5, $FD, $10, $08  { VMovUPD Ymm1,[EAx] }
          Mov EAx, Result
          Db $C5, $F5, $59, $C0  { VMulPD Ymm0,Ymm1,Ymm0 }
          Db $C5, $FD, $11, $00  { VMovUPD [EAx],Ymm0 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision VFP version of Multiply *)
    Procedure Multiply_VFP_Single( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FLdD D6, [ R1, Vector_3D_Type.X ]
          FLdD D7, [ R1, Vector_3D_Type.Z ]
          LdR R0, Result
          FMulS S8, S8, S12 (* This multiplies both vectors together *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision VFP version of Multiply *)
    Procedure Multiply_VFP_Double( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, A
          LdR R1, B
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FLdD D8, [ R1, Vector_3D_Type.X ]
          FLdD D9, [ R1, Vector_3D_Type.Y ]
          FLdD D10, [ R1, Vector_3D_Type.Z ]
          FLdD D11, [ R1, Vector_3D_Type.W ]
          LdR R0, Result
          FMulD D4, D4, D8 (* This multipies both vectors together *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Y ]
          FStD D6, [ R0, Vector_3D_Type.Z ]
          FStD D7, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10', 'D11' ];
       {$Else}
        Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision Neon version of Multiply *)
    Procedure Multiply_Neon_Single( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, A
          LdR R1, B
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VLd1.32 Q1, [ R1 ]
          LdR R0, Result
          VMul.F32 Q0, Q0, Q1
          VSt1.32 Q0, [ R0 ]
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32 Q0,[R0] *)
          .Long 0xF4212A8F  (* VLd1.32 Q1,[R1] *)
          LdR R0, Result
          .Long 0xF3000D52  (* VMul.F32 Q0,Q0,Q1 *)
          .Long 0xF4000A8F  (* VSt1.32 Q0,[R0] *)
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          LdR X0, Result
          FMul V0.4S, V0.4S, V1.4S
          St1 { V0.4S }, [ X0 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          LdR X0, Result
          .Long 0x6E21DC00  (* FMul V0.4S,V0.4S,V1.4S *)
          .Long 0x4C007800  (* St1 {V0.4S},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision Neon version of Multiply *)
    Procedure Multiply_Neon_Double( Var A, B, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Multiply_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, A
          LdR X1, B
         {$IfDef Neon}
          Ld1 { V0.D2, V1.D2 }, [ X0 ]
          Ld1 { V2.D2, V3.D2 }, [ X1 ]
          LdR X0, Result
          FMul V0.2D, V0.2D, V2.2D
          FMul V1.2D, V1.2D, V3.2D
          St1 { V0.D2, V1.D2 }, [ X0 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.D2,V1.D2},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.D2,V3.D2},[X1] *)
          LdR X0, Result
          .Long 0x6E62DC00  (* FMul V0.2D,V0.2D,V2.2D *)
          .Long 0x6E63DC21  (* FMul V1.2D,V1.2D,V3.2D *)
          .Long 0x4C00AC00  (* St1 {V0.D2,V1.D2},[X0] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1', 'Q2', 'Q3' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Divide.

    As previously defined.

***************************************)

   (* Thie normal version of divide *)
    Procedure Divide_Normal( Var Value, Divisor, Result: Vector_3D_Type );
      Const
        Title = 'Divide_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If ( Divisor.X <> 0.0 ) and ( Divisor.Y <> 0.0 ) and
           ( Divisor.Z <> 0.0 ) and ( Divisor.W <> 0.0 )
          then
            With Result do
              Begin
                X := Value.X / Divisor.X;
                Y := Value.Y / Divisor.Y;
                Z := Value.Z / Divisor.Z;
                W := Value.W / Divisor.W;
              End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Divide *)
    Procedure Divide_Single( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Value
          Mov RBx, Divisor
          FLdZ
          FLd dword ptr [ RBx ].Vector_3D_Type.X
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd dword ptr [ RBx ].Vector_3D_Type.Y
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd dword ptr [ RBx ].Vector_3D_Type.Z
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd dword ptr [ RBx ].Vector_3D_Type.W
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          Mov RDx, Result
          FLd dword ptr [ RAx ].Vector_3D_Type.X
          FDiv dword ptr [ RBx ].Vector_3D_Type.X
          FStP dword ptr [ RDx ].Vector_3D_Type.X
          Fld dword ptr [ RAx ].Vector_3D_Type.Y
          FDiv dword ptr [ RBx ].Vector_3D_Type.Y
          FStP dword ptr [ RDx ].Vector_3D_Type.Y
          FLd dword ptr [ RAx ].Vector_3D_Type.Z
          FDiv dword ptr [ RBx ].Vector_3D_Type.Z
          FStP dword ptr [ RDx ].Vector_3D_Type.Z
          FLd dword ptr [ RAx ].Vector_3D_Type.W
          FDiv dword ptr [ RBx ].Vector_3D_Type.W
          FStP dword ptr [ RDx ].Vector_3D_Type.W
          @Out:
          FWait
        End [ 'RAx', 'RBx', 'RDx', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
        If ( Divisor.X <> Zero_Value_S ) and ( Divisor.Y <> Zero_Value_S ) and
           ( Divisor.Z <> Zero_Value_S ) and ( Divisor.W <> Zero_Value_S )
          then
            Begin
             {$IfDef SpeedPascal}
              Asm
                Mov EAx, Value
                Mov EBx, Divisor
                Mov EDi, Result
                FLd dword ptr [ EAx ].Vector_3D_Type.X
                FLd dword ptr [ EBx ].Vector_3D_Type.X
                FDivP
                FStP dword ptr [ EDi ].Vector_3D_Type.X
                FLd dword ptr [ EAx ].Vector_3D_Type.Y
                FLd dword ptr [ EBx ].Vector_3D_Type.Y
                FDivP
                FStP dword ptr [ EDi ].Vector_3D_Type.Y
                FLd dword ptr [ EAx ].Vector_3D_Type.Z
                FLd dword ptr [ EBx ].Vector_3D_Type.Z
                FDivP
                FStP dword ptr [ EDi ].Vector_3D_Type.Z
                FLd dword ptr [ EAx ].Vector_3D_Type.W
                FLd dword ptr [ EBx ].Vector_3D_Type.W
                FDivP
                FStP dword ptr [ EDi ].Vector_3D_Type.W
                FWait
              End;
             {$Else}
              Asm
                Push EAx
                Push EBx
                Push EDi
                Mov EAx, Value
                Mov EBx, Divisor
                Mov EDi, Result
                FLd dword ptr [ EAx ].Vector_3D_Type.X
                FDiv dword ptr [ EBx ].Vector_3D_Type.X
                FStP dword ptr [ EDi ].Vector_3D_Type.X
                Fld dword ptr [ EAx ].Vector_3D_Type.Y
                FDiv dword ptr [ EBx ].Vector_3D_Type.Y
                FStP dword ptr [ EDi ].Vector_3D_Type.Y
                FLd dword ptr [ EAx ].Vector_3D_Type.Z
                FDiv dword ptr [ EBx ].Vector_3D_Type.Z
                FStP dword ptr [ EDi ].Vector_3D_Type.Z
                FLd dword ptr [ EAx ].Vector_3D_Type.W
                FDiv dword ptr [ EBx ].Vector_3D_Type.W
                FStP dword ptr [ EDi ].Vector_3D_Type.W
                Pop EDi
                Pop EBx
                Pop EAx
                FWait
              End;
             {$EndIf} {SP}
            End;
       {$Else}
       {$IfDef Intel16}
        If ( Divisor.X <> Zero_Value_D ) and ( Divisor.Y <> Zero_Value_D ) and
           ( Divisor.Z <> Zero_Value_D ) and ( Divisor.W <> Zero_Value_D )
          then
            Asm
              Push Ds
              LDs Si, Value
              LEs Di, Divisor
              FLd dword ptr [ Ds:Si ].Vector_3D_Type.X
              FDiv dword ptr [ Es:Di ].Vector_3D_Type.X
              FLd dword ptr [ Ds:Si ].Vector_3D_Type.Y
              FDiv dword ptr [ Es:Di ].Vector_3D_Type.Y
              FLd dword ptr [ Ds:Si ].Vector_3D_Type.Z
              FDiv dword ptr [ Es:Di ].Vector_3D_Type.Z
              FLd dword ptr [ Ds:Si ].Vector_3D_Type.W
              FDiv dword ptr [ Es:Di ].Vector_3D_Type.W
              LEs Di, Result
              Pop Ds
              FStP dword ptr [ Es:Di ].Vector_3D_Type.W
              FStP dword ptr [ Es:Di ].Vector_3D_Type.Z
              FStP dword ptr [ Es:Di ].Vector_3D_Type.Y
              FStP dword ptr [ Es:Di ].Vector_3D_Type.X
              FWait
            End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        If ( Divisor.X <> 0.0 ) and ( Divisor.Y <> 0.0 ) and ( Divisor.Z <> 0.0 ) and ( Divisor.W <> 0.0 )
          then
            Asm
              LdR R0, Value
              LdR R1, Divisor
              LdR R2, Result
              LdFS F0, [ R0, Vector_3D_Type.X ]
              LdFS F1, [ R1, Vector_3D_Type.X ]
              DvFS F2, F0, F1
              LdFS F0, [ R0, Vector_3D_Type.Y ]
              LdFS F1, [ R1, Vector_3D_Type.Y ]
              StFS F2, [ R2, Vector_3D_Type.X ]
              DvFS F2, F0, F1
              LdFS F0, [ R0, Vector_3D_Type.Z ]
              LdFS F1, [ R1, Vector_3D_Type.Z ]
              StFS F2, [ R2, Vector_3D_Type.Y ]
              DvFS F2, F0, F1
              LdFS F0, [ R0, Vector_3D_Type.W ]
              LdFS F1, [ R1, Vector_3D_Type.W ]
              StFS F2, [ R2, Vector_3D_Type.Z ]
              DvFS F2, F0, F1
              StFS F2, [ R2, Vector_3D_Type.W ]
            End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Value
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          LdR R0, Divisor
          FLdD D2, [ R0, Vector_3D_Type.X ]
          FLdD D3, [ R0, Vector_3D_Type.Z ]
          FCmpZS S4
          FMStat
          FDivSNE S0, S0, S4
          FCmpZS S5
          FMStat
          FDivSNE S1, S1, S5
          FCmpZS S6
          FMStat
          FDivSNE S2, S2, S6
          FCmpZS S7
          FMStat
          FDivSNE S3, S3, S7
          LdR R0, Result
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Value
          LdR X1, Divisor
          LdR X2, Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S4, S5, [ X1, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          LdP S6, S7, [ X1, Vector_3D_Type.Z ]
          FCmp S4, #0
          B.Eq .LOut
          FDiv S0, S0, S4
          FCmp S5, #0
          B.Eq .LOut
          FDiv S1, S1, S5
          FCmp S6, #0
          B.Eq .LOut
          FDiv S2, S2, S6
          FCmp S7, #0
          B.Eq .LOut
          FDiv S3, S3, S7
          StP S0, S1, [ X2, Vector_3D_Type.X ]
          StP S2, S3, [ X2, Vector_3D_Type.Z ]
          .LOut:
        End [ 'X0', 'X1', 'X2', 'S0', 'S1', 'S2', 'S3', 'S4', 'S5', 'S6', 'S7' ];
       {$Else}
        If ( Divisor.X <> 0.0 ) and ( Divisor.Y <> 0.0 ) and ( Divisor.Z <> 0.0 ) and ( Divisor.W <> 0.0 )
          then
            With Result do
              Begin
                X := Value.X / Divisor.X;
                Y := Value.Y / Divisor.Y;
                Z := Value.Z / Divisor.Z;
                W := Value.W / Divisor.W;
              End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision version of Divide *)  {SSE=2}
    Procedure Divide_Double( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Value
          Mov RBx, Divisor
          FLdZ
          FLd qword ptr [ RBx ].Vector_3D_Type.X
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd qword ptr [ RBx ].Vector_3D_Type.Y
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd qword ptr [ RBx ].Vector_3D_Type.Z
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd qword ptr [ RBx ].Vector_3D_Type.W
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          Mov RDx, Result
          FLd qword ptr [ RAx ].Vector_3D_Type.X
          FDiv qword ptr [ RBx ].Vector_3D_Type.X
          FStP qword ptr [ RDx ].Vector_3D_Type.X
          Fld qword ptr [ RAx ].Vector_3D_Type.Y
          FDiv qword ptr [ RBx ].Vector_3D_Type.Y
          FStP qword ptr [ RDx ].Vector_3D_Type.Y
          FLd qword ptr [ RAx ].Vector_3D_Type.Z
          FDiv qword ptr [ RBx ].Vector_3D_Type.Z
          FStP qword ptr [ RDx ].Vector_3D_Type.Z
          FLd qword ptr [ RAx ].Vector_3D_Type.W
          FDiv qword ptr [ RBx ].Vector_3D_Type.W
          FStP qword ptr [ RDx ].Vector_3D_Type.W
          @Out:
          FWait
        End [ 'RAx', 'RBx', 'RDx', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
        If ( Divisor.X <> Zero_Value_D ) and ( Divisor.Y <> Zero_Value_D ) and
           ( Divisor.Z <> Zero_Value_D ) and ( Divisor.W <> Zero_Value_D )
          then
           {$IfDef SpeedPascal}
            Asm
              Mov EAx, Value
              Mov EBx, Divisor
              Mov EDi, Result
              FLd qword ptr [ EAx ].Vector_3D_Type.X
              FLd qword ptr [ EBx ].Vector_3D_Type.X
              FDivP
              FStP qword ptr [ EDi ].Vector_3D_Type.X
              FLd qword ptr [ EAx ].Vector_3D_Type.Y
              FLd qword ptr [ EBx ].Vector_3D_Type.Y
              FDivP
              FStP qword ptr [ EDi ].Vector_3D_Type.Y
              FLd qword ptr [ EAx ].Vector_3D_Type.Z
              FLd qword ptr [ EBx ].Vector_3D_Type.Z
              FDivP
              FStP qword ptr [ EDi ].Vector_3D_Type.Z
              FLd qword ptr [ EAx ].Vector_3D_Type.W
              FLd qword ptr [ EBx ].Vector_3D_Type.W
              FDivP
              FStP qword ptr [ EDi ].Vector_3D_Type.W
              FWait
            End;
           {$Else}
            Asm
              Push EAx
              Push EBx
              Push EDi
              Mov EAx, Value
              Mov EBx, Divisor
              Mov EDi, Result
              FLd qword ptr [ EAx ].Vector_3D_Type.X
              FDiv qword ptr [ EBx ].Vector_3D_Type.X
              FStP qword ptr [ EDi ].Vector_3D_Type.X
              Fld qword ptr [ EAx ].Vector_3D_Type.Y
              FDiv qword ptr [ EBx ].Vector_3D_Type.Y
              FStP qword ptr [ EDi ].Vector_3D_Type.Y
              FLd qword ptr [ EAx ].Vector_3D_Type.Z
              FDiv qword ptr [ EBx ].Vector_3D_Type.Z
              FStP qword ptr [ EDi ].Vector_3D_Type.Z
              FLd qword ptr [ EAx ].Vector_3D_Type.W
              FDiv qword ptr [ EBx ].Vector_3D_Type.W
              FStP qword ptr [ EDi ].Vector_3D_Type.W
              Pop EDi
              Pop EBx
              Pop EAx
              FWait
            End;
           {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        If ( Divisor.X <> Zero_Value_D ) and ( Divisor.Y <> Zero_Value_D ) and
           ( Divisor.Z <> Zero_Value_D ) and ( Divisor.W <> Zero_Value_D )
          then
            Asm
              Push Ds
              LDs Si, Value
              LEs Di, Divisor
              FLd qword ptr [ Ds:Si ].Vector_3D_Type.X
              FDiv qword ptr [ Es:Di ].Vector_3D_Type.X
              FLd qword ptr [ Ds:Si ].Vector_3D_Type.Y
              FDiv qword ptr [ Es:Di ].Vector_3D_Type.Y
              FLd qword ptr [ Ds:Si ].Vector_3D_Type.Z
              FDiv qword ptr [ Es:Di ].Vector_3D_Type.Z
              FLd qword ptr [ Ds:Si ].Vector_3D_Type.W
              FDiv qword ptr [ Es:Di ].Vector_3D_Type.W
              LEs Di, Result
              Pop Ds
              FStP qword ptr [ Es:Di ].Vector_3D_Type.W
              FStP qword ptr [ Es:Di ].Vector_3D_Type.Z
              FStP qword ptr [ Es:Di ].Vector_3D_Type.Y
              FStP qword ptr [ Es:Di ].Vector_3D_Type.X
              FWait
            End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        If ( Divisor.X <> 0.0 ) and ( Divisor.Y <> 0.0 ) and ( Divisor.Z <> 0.0 ) and ( Divisor.W <> 0.0 )
          then
            Asm
              LdR R0, Value
              LdR R1, Divisor
              LdR R2, Result
              LdFD F0, [ R0, Vector_3D_Type.X ]
              LdFD F1, [ R1, Vector_3D_Type.X ]
              DvFD F2, F0, F1
              LdFD F0, [ R0, Vector_3D_Type.Y ]
              LdFD F1, [ R1, Vector_3D_Type.Y ]
              StFD F2, [ R2, Vector_3D_Type.X ]
              DvFD F2, F0, F1
              LdFD F0, [ R0, Vector_3D_Type.Z ]
              LdFD F1, [ R1, Vector_3D_Type.Z ]
              StFD F2, [ R2, Vector_3D_Type.Y ]
              DvFD F2, F0, F1
              LdFD F0, [ R0, Vector_3D_Type.W ]
              LdFD F1, [ R1, Vector_3D_Type.W ]
              StFD F2, [ R2, Vector_3D_Type.Z ]
              DvFD F2, F0, F1
              StFD F2, [ R2, Vector_3D_Type.W ]
            End [ 'R0', 'R1', 'R2', 'F0', 'F1', 'F2' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Value
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          LdR R0, Divisor
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FCmpZD D4
          FMStat
          FDivDNE D0, D0, D4
          FCmpZD D5
          FMStat
          FDivDNE D1, D1, D5
          FCmpZD D6
          FMStat
          FDivDNE D2, D2, D6
          FCmpZD D7
          FMStat
          FDivDNE D3, D3, D7
          LdR R0, Result
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Y ]
          FStD D2, [ R0, Vector_3D_Type.Z ]
          FStD D3, [ R0, Vector_3D_Type.W ]
        End [ 'R0', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        Unfinished.
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Value
          LdR X1, Divisor
          LdR X2, Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D4, D5, [ X1, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          LdP D6, D7, [ X1, Vector_3D_Type.Z ]
          FCmp D4, #0
          B.Eq .LOut
          FDiv D0, D0, D4
          FCmp D5, #0
          B.Eq .LOut
          FDiv D1, D1, D5
          FCmp D6, #0
          B.Eq .LOut
          FDiv D2, D2, D6
          FCmp D7, #0
          B.Eq .LOut
          FDiv D3, D3, D7
          StP D0, D1, [ X2, Vector_3D_Type.X ]
          StP D2, D3, [ X2, Vector_3D_Type.Z ]
          .LOut:
        End [ 'X0', 'X1', 'X2', 'D0', 'D1', 'D2', 'D3', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        If ( Divisor.X <> 0.0 ) and ( Divisor.Y <> 0.0 ) and ( Divisor.Z <> 0.0 ) and ( Divisor.W <> 0.0 )
          then
            With Result do
              Begin
                X := Value.X / Divisor.X;
                Y := Value.Y / Divisor.Y;
                Z := Value.Z / Divisor.Z;
                W := Value.W / Divisor.W;
              End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The extended precision version of Divide *)  {SSE=2}
    Procedure Divide_Extended( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_Extended';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Value
          Mov RBx, Divisor
          FLdZ
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          FLdZ
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FComI
          FComPP { Just to double pop stack }
          JE @Out
          Mov RDx, Result
          FLd tbyte ptr [ RAx ].Vector_3D_Type.X
          FLd tbyte ptr [ RBx ].Vector_3D_Type.X
          FDivP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.X
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Y
          FDivP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.Y
          FLd tbyte ptr [ RAx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RBx ].Vector_3D_Type.Z
          FDivP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.Z
          FLd tbyte ptr [ RAx ].Vector_3D_Type.W
          FLd tbyte ptr [ RBx ].Vector_3D_Type.W
          FDivP
          FStP tbyte ptr [ RDx ].Vector_3D_Type.W
          @Out:
          FWait
        End [ 'RAx', 'RBx', 'RDx', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
        If ( Divisor.X <> Zero_Value_E ) and ( Divisor.Y <> Zero_Value_E ) and
           ( Divisor.Z <> Zero_Value_E ) and ( Divisor.W <> Zero_Value_E )
          then
            Asm
              Push EAx
              Push EBx
              Push EDi
              Mov EAx, Value
              Mov EBx, Divisor
              Mov EDi, Result
              FLd tbyte ptr [ EAx ].Vector_3D_Type.X
              FLd tbyte ptr [ EBx ].Vector_3D_Type.X
              FDivP
              FStP tbyte ptr [ EDi ].Vector_3D_Type.X
              Fld tbyte ptr [ EAx ].Vector_3D_Type.Y
              Fld tbyte ptr [ EBx ].Vector_3D_Type.Y
              FDivP
              FStP tbyte ptr [ EDi ].Vector_3D_Type.Y
              FLd tbyte ptr [ EAx ].Vector_3D_Type.Z
              FLd tbyte ptr [ EBx ].Vector_3D_Type.Z
              FDivP
              FStP tbyte ptr [ EDi ].Vector_3D_Type.Z
              FLd tbyte ptr [ EAx ].Vector_3D_Type.W
              FLd tbyte ptr [ EBx ].Vector_3D_Type.W
              FDivP
              FStP tbyte ptr [ EDi ].Vector_3D_Type.W
              Pop EDi
              Pop EBx
              Pop EAx
              FWait
            End;
       {$Else}
       {$IfDef Intel16}
        If ( Divisor.X <> Zero_Value_E ) and ( Divisor.Y <> Zero_Value_E ) and
           ( Divisor.Z <> Zero_Value_E ) and ( Divisor.W <> Zero_Value_E )
          then
            Asm
              Push Ds
              LDs Si, Value
              LEs Di, Divisor
              FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.X
              FLd tbyte ptr [ Es:Di ].Vector_3D_Type.X
              FDivP
              FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Y
              FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Y
              FDivP
              FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.Z
              FLd tbyte ptr [ Es:Di ].Vector_3D_Type.Z
              FDivP
              FLd tbyte ptr [ Ds:Si ].Vector_3D_Type.W
              FLd tbyte ptr [ Es:Di ].Vector_3D_Type.W
              FDivP
              LEs Di, Result
              Pop Ds
              FStP tbyte ptr [ Es:Di ].Vector_3D_Type.W
              FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Z
              FStP tbyte ptr [ Es:Di ].Vector_3D_Type.Y
              FStP tbyte ptr [ Es:Di ].Vector_3D_Type.X
              FWait
            End;
       {$Else}
        If ( Divisor.X <> 0.0 ) and ( Divisor.Y <> 0.0 ) and ( Divisor.Z <> 0.0 ) and ( Divisor.W <> 0.0 )
          then
            With Result do
              Begin
                X := Value.X / Divisor.X;
                Y := Value.Y / Divisor.Y;
                Z := Value.Z / Divisor.Z;
                W := Value.W / Divisor.W;
              End;
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision SSE version of Divide *)  {SSE=2}
    Procedure Divide_SSE_Single( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Divisor
          Mov R9, Value
          XOrPS Xmm0, Xmm0
          MovUPS Xmm1, [ R8 ]
          MovUPS Xmm2, [ R9 ]
          CmpEqPS Xmm0, Xmm1
          MovMskPS EAx, Xmm0
          Or EAx, EAx
          JNZ @Out
          DivPS Xmm2, Xmm1
          Mov R10, Result
          MovUPS [ R10 ], Xmm2
          @Out:
        End [ 'RAx', 'R8', 'R9', 'R10', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov EAx, Divisor
          Db $66, $0F, $57, $C0  { XOrPS Xmm0,Xmm0 }
          Db $0F, $10, $08       { MovUPS Xmm1,[EAx] }
          Db $0F, $C2, $C1, $00  { CmpEqPS Xmm0,Xmm1 }
          Db $0F, $50, $C0       { MovMskPS EAx,Xmm0 }
          Or EAx, EAx
          JNZ !Out
          Mov EAx, Value
          Db $0F, $10, $00       { MovUPS Xmm0,[EAx] }
          Mov EAx, Result
          Db $0F, $5E, $C1       { DivPS Xmm0,Xmm1 }
          Db $0F, $11, $00       { MovUPS [EAx], Xmm0 }
          !Out:
        End;
       {$Else}
        Asm
          Push EAx
          Mov EAx, Divisor
         {$IfDef KnowSSE}
          XOrPS Xmm0, Xmm0
          MovUPS Xmm1, [ EAx ]
          CmpEqPS Xmm0, Xmm1
          MovMskPS EAx, Xmm0
          Or EAx, EAx
          JNZ @Out
          Mov EAx, Value
          MovUPS Xmm0, [ EAx ]
          Mov EAx, Result
          DivPS Xmm0, Xmm1
          MovUPS [ EAx ], Xmm0
         {$Else}
          Db $66, $0F, $57, $C0  { XOrPS Xmm0,Xmm0 }
          Db $0F, $10, $08       { MovUPS Xmm1,[EAx] }
          Db $0F, $C2, $C1, $00  { CmpEqPS Xmm0,Xmm1 }
          Db $0F, $50, $C0       { MovMskPS EAx,Xmm0 }
          Or EAx, EAx
          JNZ @Out
          Mov EAx, Value
          Db $0F, $10, $00       { MovUPS Xmm0,[EAx] }
          Mov EAx, Result
          Db $0F, $5E, $C1       { DivPS Xmm0,Xmm1 }
          Db $0F, $11, $00       { MovUPS [EAx],Xmm0 }
         {$EndIf} {SSE}
          @Out:
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision SSE version of Divide *)  {SSE=2}
    Procedure Divide_SSE_Double( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Divisor
          XOrPD Xmm0, Xmm0
          MovUPD Xmm1, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm2, [ RAx ].Vector_3D_Type.Z
          CmpEqPD Xmm0, Xmm1
          MovMskPD R8d, Xmm0
          XOrPD Xmm0, Xmm0
          CmpEqPD Xmm0, Xmm2
          MovMskPD R9d, Xmm0
          Or R8d, R9d
          JNZ @Out
          Mov RAx, Value
          MovUPD Xmm3, [ RAx ].Vector_3D_Type.X
          MovUPD Xmm4, [ RAx ].Vector_3D_Type.Z
          DivPD Xmm3, Xmm1
          DivPD Xmm4, Xmm2
          Mov RAx, Result
          MovUPD [ RAx ].Vector_3D_Type.X, Xmm3
          MovUPD [ RAx ].Vector_3D_Type.Z, Xmm4
          @Out:
        End [ 'RAx', 'R8', 'R9', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3', 'Xmm4' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov ECx, Divisor
          Db $66, $0F, $57, $C0       { XOrPD Xmm0,Xmm0 }
          Db $66, $0F, $10, $09       { MovUPD Xmm1,[ECx] }
          Db $66, $0F, $C2, $C1, $00  { CmpEqPD Xmm0,Xmm1 }
          Db $66, $0F, $50, $C8       { MovMskPD ECx,Xmm0 }
          Or ECx, ECx
          JNZ !Out
          Mov ECx, Divisor
          Db $66, $0F, $57, $C0       { XOrPD Xmm0,Xmm0 }
          Db $66, $0F, $10, $51, 16   { MovUPD Xmm2,[ECx+16] }
          Db $66, $0F, $C2, $C2, $00  { CmpEqPD Xmm0,Xmm2 }
          Db $66, $0F, $50, $C8       { MovMskPD ECx,Xmm0 }
          Or ECx, ECx
          JNZ !Out
          Mov ECx, Value
          Db $66, $0F, $10, $19       { MovUPD Xmm3,[ECx] }
          Db $66, $0F, $10, $61, 16   { MovUPD Xmm4,[ECx+16] }
          Mov ECx, Result
          Db $66, $0F, $5E,$D9        { DivPD Xmm3,Xmm1 }
          Db $66, $0F, $5E, $E2       { DivPD Xmm4,Xmm2 }
          Db $66, $0F, $11, $19       { MovUPD [ECx],Xmm3 }
          Db $66, $0F, $11, $61, 16   { MovUPD [ECx+16],Xmm4 }
          !Out:
        End;
       {$Else}
        Asm
          Push EAx
          Push EBx
          Mov EAx, Divisor
         {$IfDef KnowSSE}
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm2, [ EAx ].Vector_3D_Type.Z
          XOrPD Xmm0, Xmm0
          CmpEqPD Xmm0, Xmm1
          MovMskPD EBx, Xmm0
          XOrPD Xmm0, Xmm0
          CmpEqPD Xmm0, Xmm2
          MovMskPD EAx, Xmm0
          Or EBx, EAx
          JNZ @Out
          Mov EAx, Value
          MovUPD Xmm3, [ EAx ].Vector_3D_Type.X
          MovUPD Xmm4, [ EAx ].Vector_3D_Type.Z
          DivPD Xmm3, Xmm1
          DivPD Xmm4, Xmm2
          Mov EAx, Result
          MovUPD [ EAx ].Vector_3D_Type.X, Xmm3
          MovUPD [ EAx ].Vector_3D_Type.Z, Xmm4
         {$Else}
          Db $66, $0F, $10, $08       { MovUPD Xmm1,[EAx].Vector_3D_Type.X }
          Db $66, $0F, $10, $50, 16   { MovUPD Xmm2,[EAx].Vector_3D_Type.Z }
          Db $66, $0F, $57, $C0       { XOrPD Xmm0,Xmm0 }
          Db $66, $0F, $C2, $C1, $00  { CmpEqPD Xmm0,Xmm1 }
          Db $66, $0F, $50, $D8       { MovMskPD EBx,Xmm0 }
          Db $66, $0F, $57, $C0       { XOrPD Xmm0,Xmm0 }
          Db $66, $0F, $C2, $C2, $00  { CmpEqPD Xmm0,Xmm2 }
          Db $66, $0F, $50, $C0       { MovMskPD EAx, Xmm0 }
          Or EBx, EAx
          JNZ @Out
          Mov EAx, Value
          Db $66, $0F, $10, $18       { MovUPD Xmm3,[EAx].Vector_3D_Type.X }
          Db $66, $0F, $10, $60, 16   { MovUPD Xmm4,[EAx].Vector_3D_Type.Z }
          Db $66, $0F, $5E, $D9       { DivPD Xmm3,Xmm1 }
          Db $66, $0F, $5E, $E2       { DivPD Xmm4,Xmm2 }
          Mov EAx, Result
          Db $66, $0F, $11, $18       { MovUPD [EAx].Vector_3D_Type.X,Xmm3 }
          Db $66, $0F, $11, $60, 16   { MovUPD [EAx].Vector_3D_Type.Z,Xmm4 }
         {$EndIf}
          @Out:
          Pop EBx
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision AVX version of Divide *)  {AVX=1 }
    Procedure Divide_AVX_Double( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov R8, Divisor
          Mov R9, Value
          VXOrPD Ymm0, Ymm0, Ymm0
          VMovUPD Ymm1, [ R8 ]
          VMovUPD Ymm2, [ R9 ]
          VCmpEqPD Ymm0, Ymm0, Ymm1
          VMovMskPD EAx, Ymm0
          Or EAx, EAx
          JNZ @Out
          VDivPD Ymm0, Ymm2, Ymm1
          Mov R9, Result
          VMovUPD [ R9 ], Ymm0
          @Out:
        End [ 'EAx', 'R8', 'R9', 'Ymm0', 'Ymm1', 'Ymm2' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov ECx, Divisor
          Db $C5, $FD, $57, $C0       { VXOrPD Ymm0,Ymm0,Ymm0 }
          Db $C5, $FD, $10, $09       { VMovUPD Ymm1,[ECx] }
          Db $C5, $FD, $C2, $C1, $00  { VCmpEqPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $50, $C8       { VMovMskPD ECx,Ymm0 }
          Or ECx, ECx
          JNZ !Out
          Mov ECx, Value
          Db $C5, $FD, $10, $01       { VMovUPD Ymm0,[ECx] }
          Mov ECx, Result
          Db $C5, $FD, $5E, $C1       { VDivPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $11, $01       { VMovUPD [ECx],Ymm0 }
          !Out:
        End;
       {$Else}
        Asm
          Push ECx
          Mov ECx, Divisor
         {$IfDef KnowAVX}
          VXOrPD Ymm0, Ymm0, Ymm0
          VMovUPD Ymm1, [ ECx ]
          VCmpEqPD Ymm0, Ymm0, Ymm1
          VMovMskPD ECx, Ymm0
          Or ECx, ECx
          JNZ @Out
          Mov ECx, Value
          VMovUPD Ymm0, [ ECx ]
          Mov ECx, Result
          VDivPD Ymm0, Ymm0, Ymm1
          VMovUPD [ ECx ], Ymm0
         {$Else}
          Db $C5, $FD, $57, $C0       { VXOrPD Ymm0,Ymm0,Ymm0 }
          Db $C5, $FD, $10, $09       { VMovUPD Ymm1,[ECx] }
          Db $C5, $FD, $C2, $C1, $00  { VCmpEqPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $50, $C8       { VMovMskPD ECx,Ymm0 }
          Or ECx, ECx
          JNZ @Out
          Mov ECx, Value
          Db $C5, $FD, $10, $01       { VMovUPD Ymm0,[ECx] }
          Mov ECx, Result
          Db $C5, $FD, $5E, $C1       { VDivPD Ymm0,Ymm0,Ymm1 }
          Db $C5, $FD, $11, $01       { VMovUPD [ECx],Ymm0 }
         {$EndIf} {AVX}
          @Out:
          Pop ECx
        End;
       {$EndIf} {SP}
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision VFP version of Divide *)
    Procedure Divide_VFP_Single( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_VFP_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Value
          LdR R1, Divisor
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Z ]
          FLdD D6, [ R1, Vector_3D_Type.X ]
          FLdD D7, [ R1, Vector_3D_Type.Z ]
          LdR R0, Result
          FCmpZS S12
          FMStat
          BEq .LOut
          FCmpZS S13
          FMStat
          BEq .LOut
          FCmpZS S14
          FMStat
          BEq .LOut
          FCmpZS S15
          FMStat
          BEq .LOut
          FDivS S8, S8, S12 (* This does the entire vector *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Z ]
          .LOut:
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7' ];
       {$Else}
        Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision VFP version of Divide *)
    Procedure Divide_VFP_Double( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_VFP_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
       {$IfDef VFP}
        Asm
          LdR R0, Value
          LdR R1, Divisor
          FLdD D4, [ R0, Vector_3D_Type.X ]
          FLdD D5, [ R0, Vector_3D_Type.Y ]
          FLdD D6, [ R0, Vector_3D_Type.Z ]
          FLdD D7, [ R0, Vector_3D_Type.W ]
          FLdD D8, [ R1, Vector_3D_Type.X ]
          FLdD D9, [ R1, Vector_3D_Type.Y ]
          FLdD D10, [ R1, Vector_3D_Type.Z ]
          FLdD D11, [ R1, Vector_3D_Type.W ]
          LdR R0, Result
          FCmpZD D8
          FMStat
          BEq .LOut
          FCmpZD D9
          FMStat
          BEq .LOut
          FCmpZD D10
          FMStat
          BEq .LOut
          FCmpZD D11
          FMStat
          BEq .LOut
          FDivD D4, D4, D8 (* This does the entire vector *)
          FStD D4, [ R0, Vector_3D_Type.X ]
          FStD D5, [ R0, Vector_3D_Type.Y ]
          FStD D6, [ R0, Vector_3D_Type.Z ]
          FStD D7, [ R0, Vector_3D_Type.W ]
          .LOut:
        End [ 'R0', 'R1', 'D4', 'D5', 'D6', 'D7', 'D8', 'D9', 'D10', 'D11' ];
       {$Else}
        Result := Zero_Vector;
       {$EndIf} {VFP}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision Neon version of Divide *)
    Procedure Divide_Neon_Single( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Value
          LdR R1, Divisor
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          VLd1.32 Q1, [ R1 ]
          LdR R0, Result
          VCmp.F32 S4, #0
          VMRS APSR_nzcv, FPSCR
          BEq .LOut
          VCmp.F32 S5, #0
          VMRS APSR_nzcv, FPSCR
          BEq .LOut
          VCmp.F32 S6, #0
          VMRS APSR_nzcv, FPSCR
          BEq .LOut
          VCmp.F32 S7, #0
          VMRS APSR_nzcv, FPSCR
          BEq .LOut
          VDiv.F32 S0, S0, S4
          VDiv.F32 S1, S1, S5
          VDiv.F32 S2, S2, S6
          VDiv.F32 S3, S3, S7
          VSt1.32 Q0, [ R0 ]
          .LOut:
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32 Q0,[R0] *)
          .Long 0xF4212A8F  (* VLd1.32 Q1,[R1] *)
          LdR R0, Result
          .Long 0xEEB52A40  (* VCmp.F32 S4,#0 *)
          .Long 0xEEF1FA10  (* VMRS APSR_nzcv,FPSCR *)
          BEq .LOut
          .Long 0xEEF52A40  (* VCmp.F32 S5,#0 *)
          .Long 0xEEF1FA10  (* VMRS APSR_nzcv,FPSCR *)
          BEq .LOut
          .Long 0xEEB53A40  (* VCmp.F32 S6,#0 *)
          .Long 0xEEF1FA10  (* VMRS APSR_nzcv,FPSCR *)
          BEq .LOut
          .Long 0xEEF53A40  (* VCmp.F32 S7,#0 *)
          .Long 0xEEF1FA10  (* VMRS APSR_nzcv,FPSCR *)
          BEq .LOut
          .Long 0xEE800A02  (* VDiv.F32 S0,S0,S4 *)
          .Long 0xEEC00AA2  (* VDiv.F32 S1,S1,S5 *)
          .Long 0xEE811A03  (* VDiv.F32 S2,S2,S6 *)
          .Long 0xEEC11AA3  (* VDiv.F32 S3,S3,S7 *)
          .Long 0xF4000A8F  (* VSt1.32 Q0,[R0] *)
          .LOut:
         {$EndIf}
        End [ 'R0', 'R1', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
       {$IfDef Arm64}
{$IfDef Old}  {47%}
        Asm
          LdR X0, Divisor
          LdR X1, Value
          LdR X2, Result
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          FCmEq V2.4S, V0.4S, 0.0  (* This produces a mask in V2 of elements in V0 that are 0.0 *)
          UMaxV S2, V2.4S          (* Get the maximum vector value in S2 *)
          UMov W0, S2
          CBNZ W0, .LOut
          FDiv V0.4S, V1.4S, V0.4S
          St1 { V0.4S }, [ X2 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          .Long 0x4EA0D802  (* FCmEq V2.4S,V0.4S,0.0 *)
          .Long 0x6EB0A842  (* UMaxV S2,V2.4S *)
          UMov W0, S2
          CBNZ W0, .LOut
          .Long 0x6E20FC20  (* FDiv V0.4S,V1.4S,V0.4S *)
          .Long 0x4C007840  (* St1 {V0.4S},[X2] *)
         {$EndIf} {Neon}
          .LOut:
        End [ 'X0', 'X1', 'X2', 'Q0', 'Q1', 'Q2' ];
{$Else}       {44%}
        Asm
          LdR X0, Divisor
          LdR X1, Value
          LdR X2, Result
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          Ld1 { V1.4S }, [ X1 ]
          FCmEq V2.4S, V0.4S, 0.0  (* This produces a mask in V2 of elements in V0 that are 0.0 *)
          Mov X0, V2.D[0]          (* Get the bottom of the mask in X0 *)
          Mov X1, V2.D[1]          (* Get the top of the mask in X1 *)
          OrR X0, X0, X1           (* Combine the masks *)
          CBNZ X0, .LOut
          FDiv V0.4S, V1.4S, V0.4S
          St1 { V0.4S }, [ X2 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4C407821  (* Ld1 {V1.4S},[X1] *)
          .Long 0x4EA0D802  (* FCmEq V2.4S,V0.4S,0.0 *)
          .Long 0x4E083C40  (* Mov X0,V2.D[0] *)
          .Long 0x4E183C41  (* Mov X1,V2.D[1] *)
          OrR X0, X0, X1
          CBNZ W0, .LOut
          .Long 0x6E20FC20  (* FDiv V0.4S,V1.4S,V0.4S *)
          .Long 0x4C007840  (* St1 {V0.4S},[X2] *)
         {$EndIf} {Neon}
          .LOut:
        End [ 'X0', 'X1', 'X2', 'Q0', 'Q1', 'Q2' ];
{$EndIf}
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision Neon version of Divide *)
    Procedure Divide_Neon_Double( Var Value, Divisor, Result: Vector_3D_Type ); Far;
      Const
        Title = 'Divide_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Divisor
          LdR X1, Value
          LdR X2, Result
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          Ld1 { V2.2D, V3.2D }, [ X1 ]
          FCmEq V4.2D, V0.2D, 0.0      (* This produces a mask in V4 of elements in V0 that are 0 *)
          FCmEq V5.2D, V1.2D, 0.0      (* This does the same for the v1 elements *)
          OrR V4.16B, V4.16B, V5.16B   (* Combine the masks together *)
          UMaxV S4, V4.4S              (* This creates a non-zero result if any element was 0.0 *)
          UMov W0, S4
          CBNZ W0, .LOut
          FDiv V0.2D, V2.2D, V0.2D
          FDiv V1.2D, V3.2D, V1.2D
          St1 { V0.2D, V1.2D }, [ X2 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4C40AC22  (* Ld1 {V2.2D,V3.2D},[X1] *)
          .Long 0x4EE0D804  (* FCmEq V4.2D,V0.2D,0.0 *)
          .Long 0x4EE0D825  (* FCmEq V5.2D,V1.2D,0.0 *)
          .Long 0x4EA51C84  (* OrR V4.16B,V4.16B,V5.16B *)
          .Long 0x6EB0A884  (* UMaxV S4,V4.4S *)
          UMov W0, S4
          CBNZ W0, .LOut
          .Long 0x6E60FC40  (* FDiv V0.2D,V2.2D,V0.2D *)
          .Long 0x6E61FC61  (* FDiv V1.2D,V3.2D,V1.2D *)
          .Long 0x4C00AC40  (* St1 {V0.2D,V1.2D},[X2] *)
         {$EndIf} {Neon}
          .LOut:
        End [ 'X0', 'X1', 'X2', 'Q0', 'Q1', 'Q2', 'Q3', 'Q4', 'Q5' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedures:  Float To Integer.

    As previously defined.

***************************************)

   (* The normal version of Float to integer *)
    Procedure Float_To_Integer_Normal( Var Vector: Vector_3D_Type; Var Result: Integers_Type );
      Const
        Title = 'Float_To_Integer_Normal';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        With Vector do
          Begin
            Result.X := Trunc( X );
            Result.Y := Trunc( Y );
            Result.Z := Trunc( Z );
            Result.W := Trunc( W );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision version of Float to integer *)
    Procedure Float_To_Integer_Single( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector
          Mov RDx, Result
          FLd dword ptr [ RSi ].Vector_3D_Type.X
          FIStP [ RDx ].Integers_Type.X
          FLd dword ptr [ RSi ].Vector_3D_Type.Y
          FIStP [ RDx ].Integers_Type.Y
          FLd dword ptr [ RSi ].Vector_3D_Type.Z
          FIStP [ RDx ].Integers_Type.Z
          FLd dword ptr [ RSi ].Vector_3D_Type.W
          FIStP [ RDx ].Integers_Type.W
          FWait
        End [ 'RDx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov ESi, Vector
          Mov EDi, Result
          FLd dword ptr [ ESi ].Vector_3D_Type.X
          FIStP [ EDi ].Integers_Type.X
          FLd dword ptr [ ESi ].Vector_3D_Type.Y
          FIStP [ EDi ].Integers_Type.Y
          FLd dword ptr [ ESi ].Vector_3D_Type.Z
          FIStP [ EDi ].Integers_Type.Z
          FLd dword ptr [ ESi ].Vector_3D_Type.W
          FIStP [ EDi ].Integers_Type.W
          FWait
        End;
       {$Else}
        Asm
          Push ESi
          Push EDi
          Mov ESi, Vector
          Mov EDi, Result
          FLd dword ptr [ ESi ].Vector_3D_Type.X
          FIStP [ EDi ].Integers_Type.X
          FLd dword ptr [ ESi ].Vector_3D_Type.Y
          FIStP [ EDi ].Integers_Type.Y
          FLd dword ptr [ ESi ].Vector_3D_Type.Z
          FIStP [ EDi ].Integers_Type.Z
          FLd dword ptr [ ESi ].Vector_3D_Type.W
          FIStP [ EDi ].Integers_Type.W
          Pop EDi
          Pop ESi
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LEs Si, Vector
          LDs Di, Result
          FLd dword ptr [ Es:Si ].Vector_3D_Type.X
          FIStP [ Ds:Di ].Integers_Type.X
          FLd dword ptr [ Es:Si ].Vector_3D_Type.Y
          FIStP [ Ds:Di ].Integers_Type.Y
          FLd dword ptr [ Es:Si ].Vector_3D_Type.Z
          FIStP [ Ds:Di ].Integers_Type.Z
          FLd dword ptr [ Es:Si ].Vector_3D_Type.W
          FIStP [ Ds:Di ].Integers_Type.W
          Pop Ds
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R2, Vector
          LdR R3, Result
          LdFS F0, [ R2, Vector_3D_Type.X ]
          FIx R0, F0
          LdFS F1, [ R2, Vector_3D_Type.Y ]
          StR R0, [ R3, Vector_3D_Type.X ]
          FIx R1, F1
          LdFS F0, [ R2, Vector_3D_Type.Z ]
          StR R1, [ R3, Vector_3D_Type.Y ]
          FIx R0, F0
          LdFS F1, [ R2, Vector_3D_Type.W ]
          StR R0, [ R3, Vector_3D_Type.Z ]
          FIx R1, F1
          StR R1, [ R3, Vector_3D_Type.W ]
        End [ 'R0', 'R1', 'R2', 'R3', 'F0', 'F1' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Z ]
          LdR R0, Result
          FtoSIS S0, S0
          FtoSIS S1, S1
          FtoSIS S2, S2
          FtoSIS S3, S3
          FStD D0, [ R0, Vector_3D_Type.X ]
          FStD D1, [ R0, Vector_3D_Type.Z ]
        End [ 'R0', 'D0', 'D1' ];
       {$Else}
        With Vector do
          Begin
            Result.X := Trunc( X );
            Result.Y := Trunc( Y );
            Result.Z := Trunc( Z );
            Result.W := Trunc( W );
          End;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Result
          LdP S0, S1, [ X0, Vector_3D_Type.X ]
          LdP S2, S3, [ X0, Vector_3D_Type.Z ]
          FCvTZS W2, S0
          FCvTZS W3, S1
          FCvTZS W4, S2
          FCvTZS W5, S3
          StR W2, [ X1, Integers_Type.X ]
          StR W3, [ X1, Integers_Type.Y ]
          StR W4, [ X1, Integers_Type.Z ]
          StR W5, [ X1, Integers_Type.W ]
        End [ 'X0', 'X1', 'W1', 'W2', 'W3', 'W4', 'W5', 'S0', 'S1', 'S2', 'S3' ];
       {$Else}
        With Vector do
          Begin
            Result.X := Trunc( X );
            Result.Y := Trunc( Y );
            Result.Z := Trunc( Z );
            Result.W := Trunc( W );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision version of Float to integer *)
    Procedure Float_To_Integer_Double( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector
          Mov RDx, Result
          FLd qword ptr [ RSi ].Vector_3D_Type.X
          FIStP [ RDx ].Integers_Type.X
          FLd qword ptr [ RSi ].Vector_3D_Type.Y
          FIStP [ RDx ].Integers_Type.Y
          FLd qword ptr [ RSi ].Vector_3D_Type.Z
          FIStP [ RDx ].Integers_Type.Z
          FLd qword ptr [ RSi ].Vector_3D_Type.W
          FIStP [ RDx ].Integers_Type.W
          FWait
        End [ 'RDx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov ESi, Vector
          Mov EDi, Result
          FLd qword ptr [ ESi ].Vector_3D_Type.X
          FIStP [ EDi ].Integers_Type.X
          FLd qword ptr [ ESi ].Vector_3D_Type.Y
          FIStP [ EDi ].Integers_Type.Y
          FLd qword ptr [ ESi ].Vector_3D_Type.Z
          FIStP [ EDi ].Integers_Type.Z
          FLd qword ptr [ ESi ].Vector_3D_Type.W
          FIStP [ EDi ].Integers_Type.W
          FWait
        End;
       {$Else}
        Asm
          Push ESi
          Push EDi
          Mov ESi, Vector
          Mov EDi, Result
          FLd qword ptr [ ESi ].Vector_3D_Type.X
          FIStP [ EDi ].Integers_Type.X
          FLd qword ptr [ ESi ].Vector_3D_Type.Y
          FIStP [ EDi ].Integers_Type.Y
          FLd qword ptr [ ESi ].Vector_3D_Type.Z
          FIStP [ EDi ].Integers_Type.Z
          FLd qword ptr [ ESi ].Vector_3D_Type.W
          FIStP [ EDi ].Integers_Type.W
          Pop EDi
          Pop ESi
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LEs Si, Vector
          LDs Di, Result
          FLd qword ptr [ Es:Si ].Vector_3D_Type.X
          FIStP [ Ds:Di ].Integers_Type.X
          FLd qword ptr [ Es:Si ].Vector_3D_Type.Y
          FIStP [ Ds:Di ].Integers_Type.Y
          FLd qword ptr [ Es:Si ].Vector_3D_Type.Z
          FIStP [ Ds:Di ].Integers_Type.Z
          FLd qword ptr [ Es:Si ].Vector_3D_Type.W
          FIStP [ Ds:Di ].Integers_Type.W
          Pop Ds
          FWait
        End;
       {$Else}
       {$IfDef Arm32}
       {$IfDef FPA}
{Untested alpha code}
        Asm
          LdR R2, Vector
          LdR R3, Result
          LdFD F0, [ R2, Vector_3D_Type.X ]
          FIx R0, F0
          LdFD F1, [ R2, Vector_3D_Type.Y ]
          StR R0, [ R3, Integers_Type.X ]
          FIx R1, F1
          LdFD F0, [ R2, Vector_3D_Type.Z ]
          StR R1, [ R3, Integers_Type.Y ]
          FIx R0, F0
          LdFD F1, [ R2, Vector_3D_Type.W ]
          StR R0, [ R3, Integers_Type.Z ]
          FIx R1, F1
          StR R1, [ R3, Integers_Type.W ]
        End [ 'R0', 'R1', 'R2', 'R3', 'F0', 'F1' ];
       {$Else}
       {$IfDef VFP}
        Asm
          LdR R0, Vector
          FLdD D0, [ R0, Vector_3D_Type.X ]
          FLdD D1, [ R0, Vector_3D_Type.Y ]
          FLdD D2, [ R0, Vector_3D_Type.Z ]
          FLdD D3, [ R0, Vector_3D_Type.W ]
          LdR R0, Result
          FtoSID S0, D0
          FtoSID S1, D1
          FtoSID S2, D2
          FtoSID S3, D3
          FStD D0, [ R0, Integers_Type.X ]
          FStD D1, [ R0, Integers_Type.Z ]
        End [ 'R0', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        Unfinished;
       {$EndIf} {VFP}
       {$EndIf} {FPA}
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Result
          LdP D0, D1, [ X0, Vector_3D_Type.X ]
          LdP D2, D3, [ X0, Vector_3D_Type.Z ]
          FCvTZS W2, D0
          FCvTZS W3, D1
          FCvTZS W4, D2
          FCvTZS W5, D3
          StR W2, [ X1, Integers_Type.X ]
          StR W3, [ X1, Integers_Type.Y ]
          StR W4, [ X1, Integers_Type.Z ]
          StR W5, [ X1, Integers_Type.W ]
        End [ 'X0', 'X1', 'W2', 'W3', 'W4', 'W5', 'D0', 'D1', 'D2', 'D3' ];
       {$Else}
        With Vector do
          Begin
            Result.X := Trunc( X );
            Result.Y := Trunc( Y );
            Result.Z := Trunc( Z );
            Result.W := Trunc( W );
          End;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The extended precision version of Float to integer *)
    Procedure Float_To_Integer_Extended( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_Extended';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RSi, Vector
          Mov RDx, Result
          FLd tbyte ptr [ RSi ].Vector_3D_Type.X
          FIStP [ RDx ].Integers_Type.X
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Y
          FIStP [ RDx ].Integers_Type.Y
          FLd tbyte ptr [ RSi ].Vector_3D_Type.Z
          FIStP [ RDx ].Integers_Type.Z
          FLd tbyte ptr [ RSi ].Vector_3D_Type.W
          FIStP [ RDx ].Integers_Type.W
          FWait
        End [ 'RDx', 'RSi', 'St(0)', 'St(1)' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov ESi, Vector
          Mov EDi, Result
          FLd tbyte ptr [ ESi ].Vector_3D_Type.X
          FIStP [ EDi ].Integers_Type.X
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
          FIStP [ EDi ].Integers_Type.Y
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
          FIStP [ EDi ].Integers_Type.Z
          FLd tbyte ptr [ ESi ].Vector_3D_Type.W
          FIStP [ EDi ].Integers_Type.W
          FWait
        End;
       {$Else}
        Asm
          Push ESi
          Push EDi
          Mov ESi, Vector
          Mov EDi, Result
          FLd tbyte ptr [ ESi ].Vector_3D_Type.X
          FIStP [ EDi ].Integers_Type.X
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Y
          FIStP [ EDi ].Integers_Type.Y
          FLd tbyte ptr [ ESi ].Vector_3D_Type.Z
          FIStP [ EDi ].Integers_Type.Z
          FLd tbyte ptr [ ESi ].Vector_3D_Type.W
          FIStP [ EDi ].Integers_Type.W
          Pop EDi
          Pop ESi
          FWait
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Push Ds
          LEs Si, Vector
          LDs Di, Result
          FLd tbyte ptr [ Es:Si ].Vector_3D_Type.X
          FIStP [ Ds:Di ].Integers_Type.X
          FLd tbyte ptr [ Es:Si ].Vector_3D_Type.Y
          FIStP [ Ds:Di ].Integers_Type.Y
          FLd tbyte ptr [ Es:Si ].Vector_3D_Type.Z
          FIStP [ Ds:Di ].Integers_Type.Z
          FLd tbyte ptr [ Es:Si ].Vector_3D_Type.W
          FIStP [ Ds:Di ].Integers_Type.W
          Pop Ds
          FWait
        End;
       {$Else}
        With Vector do
          Begin
            Result.X := Trunc( X );
            Result.Y := Trunc( Y );
            Result.Z := Trunc( Z );
            Result.W := Trunc( W );
          End;
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision SSE version of Float to integer *)  {SSE=2}
    Procedure Float_To_Integer_SSE_Single( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_SSE_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Vector
          MovUPS Xmm0, [ RAx ]
          Mov RAx, Result
          CvtPS2DQ Xmm1, Xmm0
          MovDQU [ RAx ], Xmm1
        End [ 'RAx', 'Xmm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Vector
         {$IfDef KnowSSE}
          MovUPS Xmm0, [ EAx ]
          Mov EAx, Result
          CvtPS2DQ Xmm1, Xmm0
          MovDQU [ EAx ], Xmm1
         {$Else}
          Db $0F, $10, $0        { MovUPS Xmm0,[EAx] }
          Mov EAx, Result
          Db $66, $0F, $5B, $C8  { CvtPS2DQ Xmm1,Xmm0 }
          Db $F3, $0F, $7F, $08  { MovDQU [EAx], Xmm1 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision SSE version of Float to integer *)  {SSE=2}
    Procedure Float_To_Integer_SSE_Double( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_SSE_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Vector
          MovUPD Xmm0, [ RAx ]
          MovUPD Xmm1, [ RAx ].Vector_3D_Type.Z
          Mov RAx, Result
          CvtPD2DQ Xmm2, Xmm0
          CvtPD2DQ Xmm3, Xmm1
          MovQ [ RAx ], Xmm2
          MovQ [ RAx + 8 ], Xmm3
        End [ 'RAx', 'Xmm0', 'Xmm1', 'Xmm2', 'Xmm3' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Vector
         {$IfDef KnowSSE}
          MovUPD Xmm0, [ EAx ]
          MovUPD Xmm1, [ EAx ].Vector_3D_Type.Z
          Mov EAx, Result
          CvtPD2DQ Xmm2, Xmm0
          CvtPD2DQ Xmm3, Xmm1
          MovQ [ EAx ], Xmm2
          MovQ [ EAx + 8 ], Xmm3
         {$Else}
          Db $66, $0F, $10, $00      { MovUPD Xmm0,[EAx] }
          Db $66, $0F, $10, $48, 16  { MovUPD Xmm1,[EAx+16] }
          Mov EAx, Result
          Db $F2, $0F, $E6, $D0      { CvtPD2DQ Xmm2,Xmm0 }
          Db $F2, $0F, $E6, $D9      { CvtPD2DQ Xmm3,Xmm1 }
          Db $66, $0F, $D6, $10      { MovQ [ EAx],Xmm2 }
          Db $66, $0F, $D6, $58, 8   { MovQ [ EAx+8],Xmm3 }
         {$EndIf} {SSE}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision AVX version of Float to integer *)  {AVX=1}
    Procedure Float_To_Integer_AVX_Double( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_AVX_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Vector
          Mov R8, Result
          VMovUPD Ymm0, [ RAx ]
          VCvtPD2DQ Xmm1, Ymm0
          MovDQU [ R8 ], Xmm1
        End [ 'RAx', 'R8', 'Ymm0', 'Xmm1' ];
       {$Else}
       {$IfDef Intel32}
        Asm
          Push EAx
          Mov EAx, Vector
         {$IfDef KnowAVX}
          VMovUPD Ymm0, [ EAx ]
          Mov EAx, Result
          VCvtPD2DQ Xmm1, Ymm0
          MovDQU [ EAx ], Xmm1
         {$Else}
          Db $C5, $FD, $10, $00  { VMovUPD Ymm0,[EAx] }
          Mov EAx, Result
          Db $C5, $FF, $E6, $C8  { VCvtPD2DQ Xmm1,Ymm0 }
          Db $F3, $0F, $7F, $08  { MovDQU [EAx],Xmm1 }
         {$EndIf} {AVX}
          Pop EAx
        End;
       {$Else}
       { This should never get called }
        RunError( Invalid_Function );
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The single precision Neon version of Float to integer *)
    Procedure Float_To_Integer_Neon_Single( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_Neon_Single';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdR R0, Vector
         {$IfDef Neon}
          VLd1.32 Q0, [ R0 ]
          LdR R0, Result
          VCvt.S32.F32 Q0, Q0
          VSt1.32 Q0, [ RO ]
         {$Else}
          .Long 0xF4200A8F  (* VLd1.32 Q0,[R0] *)
          LdR R0, Result
          .Long 0xF3BB0740  (* VCvt.S32.F32 Q0,Q0 *)
          .Long 0xF4000A8F  (* VSt1.32 Q0, [RO] *)
         {$EndIf}
        End [ 'R0', 'D0', 'D1' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Result
         {$IfDef Neon}
          Ld1 { V0.4S }, [ X0 ]
          FCvTZS V1.4S, V0.4S
          St1 { V1.4S }, [ X1 ]
         {$Else}
          .Long 0x4C407800  (* Ld1 {V0.4S},[X0] *)
          .Long 0x4EA1B801  (* FCvTZS V1.4S,V0.4S *)
          .Long 0x4C007821  (* St1 {V1.4S},[X1] *)
         {$EndIf}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

   (* The double precision Neon version of Float to integer *)
    Procedure Float_To_Integer_Neon_Double( Var Vector: Vector_3D_Type; Var Result: Integers_Type ); Far;
      Const
        Title = 'Float_To_Integer_Neon_Double';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm64}
        Asm
          LdR X0, Vector
          LdR X1, Result
         {$IfDef Neon}
          Ld1 { V0.2D, V1.2D }, [ X0 ]
          FCvTZS V0.2D, V0.2D
          FCvtZS V1.2D, V1.2D
          XtN V0.2S, V0.2D
          XtN2 V0.4S, V1.2D
          St1 { V0.4S }, [ X1 ]
         {$Else}
          .Long 0x4C40AC00  (* Ld1 {V0.2D,V1.2D},[X0] *)
          .Long 0x4EE1B800  (* FCvTZS V0.2D,V0.2D *)
          .Long 0x4EE1B821  (* FCvtZS V1.2D,V1.2D *)
          .Long 0x0EA12800  (* XtN V0.2S,V0.2D *)
          .Long 0x4EA12820  (* XtN2 V0.4S,V1.2D *)
          .Long 0x4C007820  (* St1 {V0.4S},[X1] *)
         {$EndIf} {Neon}
        End [ 'X0', 'X1', 'Q0', 'Q1' ];
       {$Else}
        RunError( Invalid_Function );
       {$EndIf} {Arm64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Test Matrix.

    This procedure tests the matrix against the
    remap structure to ensure that they are both
    compatible.  It stops the program if there is
    a problem.

*************************************************)

    Procedure Test_Matrix;
      Const
        Title = 'Test_Matrix';
      Var
        First: Matrix_4x4;
        Second: Remap_Matrix;
        Test: Matrix_4x4 absolute Second;
        X,
        Y: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Fill both elements }
        First[ 0, 0 ] := 0.0;
        Second.Value0x0 := 0.0;
        First[ 0, 1 ] := 1.0;
        Second.Value0x1 := 1.0;
        First[ 0, 2 ] := 2.0;
        Second.Value0x2 := 2.0;
        First[ 0, 3 ] := 3.0;
        Second.Value0x3 := 3.0;
        First[ 1, 0 ] := 4.0;
        Second.Value1x0 := 4.0;
        First[ 1, 1 ] := 5.0;
        Second.Value1x1 := 5.0;
        First[ 1, 2 ] := 6.0;
        Second.Value1x2 := 6.0;
        First[ 1, 3 ] := 7.0;
        Second.Value1x3 := 7.0;
        First[ 2, 0 ] := 8.0;
        Second.Value2x0 := 8.0;
        First[ 2, 1 ] := 9.0;
        Second.Value2x1 := 9.0;
        First[ 2, 2 ] := 10.0;
        Second.Value2x2 := 10.0;
        First[ 2, 3 ] := 11.0;
        Second.Value2x3 := 11.0;
        First[ 3, 0 ] := 12.0;
        Second.Value3x0 := 12.0;
        First[ 3, 1 ] := 13.0;
        Second.Value3x1 := 13.0;
        First[ 3, 2 ] := 14.0;
        Second.Value3x2 := 14.0;
        First[ 3, 3 ] := 15.0;
        Second.Value3x3 := 15.0;
       { Make sure that both elements are identical }
        For X := 0 to 3 do
          For Y := 0 to 3 do
            If First[ X, Y ] <> Test[ X, Y ]
              then
                Begin
                 {$IfDef Trace}
                  TDoneInt( Trace_File, Title + ': Structure mismatch error', Out_Of_Range );
                 {$EndIf}
                  RunError( Out_Of_Range );
                End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Aligned Word.

    As previously defined.

***************************************)

    Function AlignedWord( Var Element ): Boolean;
      Var
        My_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'AlignedWord starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Element
          Test Al, Word_Alignment
          SetZ My_Result
        End [ 'RAx' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov My_Result, 1
          Mov ECx, Element
          Test Cl, Word_Alignment
          JZ !Over
          Mov My_Result, 0
          !Over:
        End;
       {$Else}
        Asm
          Push EAx
          Mov EAx, Element
          Test Al, Word_Alignment
          SetZ My_Result
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Mov My_Result, True
          LEs Ax, Element
          Test Al, Word_Alignment
          JZ @Over
          Mov My_Result, False
          @Over:
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Element
          Tst R0, Word_Alignment
          MovEq R0, True
          MovNE R0, False
          StRB R0, My_Result
        End [ 'R0' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X1, Element
          Tst X1, Word_Alignment
          CSet W0, Eq
          StRB W0, My_Result
        End [ 'X0', 'X1' ];
       {$Else}
        My_Result := False;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        AlignedWord := My_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'AlignedWord finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Aligned Double Word.

    As previously defined.

***************************************)

    Function AlignedDoubleWord( Var Element ): Boolean;
      Var
        My_Result: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'AlignedDoubleWord starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov RAx, Element
          Test Al, DWord_Alignment
          SetZ My_Result
        End [ 'RAx' ];
       {$Else}
       {$IfDef Intel32}
       {$IfDef SpeedPascal}
        Asm
          Mov My_Result, 1
          Mov ECx, Element
          Test Cl, DWord_Alignment
          JZ !Over
          Mov My_Result, 0
          !Over:
        End;
       {$Else}
        Asm
          Push EAx
          Mov EAx, Element
          Test Al, DWord_Alignment
          SetZ My_Result
          Pop EAx
        End;
       {$EndIf} {SP}
       {$Else}
       {$IfDef Intel16}
        Asm
          Mov My_Result, True
          LEs Ax, Element
          Test Al, DWord_Alignment
          JZ @Over
          Mov My_Result, False
          @Over:
        End;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Element
          Tst R0, DWord_Alignment
          MovEq R0, True
          MovNE R0, False
          StRB R0, My_Result
        End [ 'R0' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X1, Element
          Tst X1, DWord_Alignment
          CSet W0, Eq
          StRB W0, My_Result
        End [ 'X0', 'X1' ];
       {$Else}
        My_Result := False;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Intel16}
       {$EndIf} {Intel32}
       {$EndIf} {AMD64}
        AlignedDoubleWord := My_Result;
       {$IfDef Trace}
        TWriteLnBoolean( Trace_File, 'AlignedDoubleWord finished, result is', My_Result );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(*************************************************

  Procedure:  Initialize.

    This procedure initializes the unit variables,
    then it tests the processor and makes the
    necessary adjustments to optimize the system.

*************************************************)

    Procedure Initialize;
      Var
        Major,
        Minor,
        Revision,
        My_Result: LongInt;
        My_Processor: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
        Vector_Code := 0;
        Using_VFP_Vectors := False;
       { Set up the default routines }
       {$IfDef FreePascal}
        Cap := @Cap_Normal;
        Same := @Same_Normal;
        Divide := @Divide_Normal;
        Multiply := @Multiply_Normal;
        Vector_Add := @Vector_Add_Normal;
        Make_Vector := @Make_Vector_Normal;
        Dot_Product := @Dot_Product_Normal;
        Vector_Scale := @Vector_Scale_Normal;
        Cross_Product := @Cross_Product_Normal;
        Absolute_Value := @Absolute_Value_Normal;
        Vector_Subtract := @Vector_Subtract_Normal;
        Matrix_Multiply := @Matrix_Multiply_Normal;
        Vector_Multiply := @Vector_Multiply_Normal;
        Float_To_Integer := @Float_To_Integer_Normal;
        Vector_Magnitude := @Vector_Magnitude_Normal;
        Vector_Magnitude2 := @Vector_Magnitude2_Normal;
       {$Else}
        Cap := Cap_Normal;
        Same := Same_Normal;
        Divide := Divide_Normal;
        Multiply := Multiply_Normal;
        Vector_Add := Vector_Add_Normal;
        Make_Vector := Make_Vector_Normal;
        Dot_Product := Dot_Product_Normal;
        Vector_Scale := Vector_Scale_Normal;
        Cross_Product := Cross_Product_Normal;
        Absolute_Value := Absolute_Value_Normal;
        Vector_Subtract := Vector_Subtract_Normal;
        Matrix_Multiply := Matrix_Multiply_Normal;
        Vector_Multiply := Vector_Multiply_Normal;
        Float_To_Integer := Float_To_Integer_Normal;
        Vector_Magnitude := Vector_Magnitude_Normal;
        Vector_Magnitude2 := Vector_Magnitude2_Normal;
       {$EndIf} {FP}
       { Now we have to test for the operating system to predetermine support }
        Get_OS_Version( Major, Minor, Revision );

       {$IfDef Intel16}
       { These are unsupported for intel 16 bit code, default to 80x87 code }
        Use_SSE := False;
        Use_AVX := False;
        Use_3DNow := False;
       {$EndIf} {Intel16}

       {$IfDef BeOS}
       { While Haiku can use these extentions, BeOS won't be able to }
       {$IfDef Intel32}
        Use_SSE := False;
        Use_AVX := False;
        Use_3DNow := False;
       {$Else}
       {$IfDef AMD64}
        { This would be the 64bit version of Haiku }
       {$Else}
        { This would be the alternate processor version of BeOS }
       {$EndIf} {AMD64}
       {$EndIf} {Intel32}
       {$EndIf} {BeOS}

       {$IfDef OS2}
        Case Minor of
          00, { OS/2 version 2.0 }
          10, { OS/2 version 2.1 }
          11: { OS/2 version 2.11 }
            Begin
              Use_AVX := False;
              Use_SSE := False;
              Use_3DNow := False;
            End;
          30: { OS/2 version 3 }
            Begin
              Use_AVX := False;
              USe_SSE := False;
              Use_3DNow := False; {Not sure, but better safe than sorry }
            End;
          40: { OS/2 version 4 }
            Begin
              Use_AVX := False;
              Use_SSE := False;
            End;
          45: { OS/2 version 4.5 and EComStation 1.0 thru 1.2 }
            Begin
              Use_AVX := False;
              Use_SSE := False; { Won't fail, but gives wrong results }
            End;
          else { Could be EComStation 2.0 or higher }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize:  OS/2 version is ' + ToStr( Major ) + '.' + ToStr( Minor ) );
             {$EndIf}
            End;
        End; {Case}
       {$EndIf} {OS/2}

       {$IfDef WindowsAll}
        Case Major of
          0 .. 3: { Versions 1 through 3.11 }
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Olde version of Windows', Major );
             {$EndIf}
              Use_AVX := False;  { Not supported in OS }
              Use_SSE := False;  { Not supported in OS }
              Use_3DNow := False; { Not sure, but better safe than sorry }
            End;
          4:
            Begin
              Use_AVX := False; { Not Supported in OS }
              Case Minor of
                0:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Windows95' );
                   {$EndIf}
                    Use_SSE := False;  { Not supported in OS }
                    Use_3DNow := False; { Not sure, but better safe than sorry }
                  End;
                10: { Windows98, both FE and SE }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Windows98' );
                   {$EndIf}
                   { SSE Tested fine on both }
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Initialize: Unknown version 4 - ', Minor );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'FastMath.Initialize: Unknown Windows version', Major );
                   {$EndIf}
                  End;
              End; {case}
            End;
          5:
            Begin
              Use_AVX := False; { Not supported in OS }
              Case Minor of
                0:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: WindowsME/2000' );
                   {$EndIf}
                  End;
                1:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: WindowsXP' );
                   {$EndIf}
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Initialize: Unknown version 5 - ', Minor );
                   {$EndIf}
                   {$IfDef ErrorDialog}
                    Error_Dialog( 'FastMath.Initialize: Unknown Windows version', Major );
                   {$EndIf}
                  End
              End; {case}
            End;
          6:
            Begin
              Case Minor of
                0:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Windows Vista' );
                   {$EndIf}
                    Use_AVX := False;
                  End;
                1:
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Windows 7' );
                   {$EndIf}
                  End;
                else
                  Begin
                   {$IfDef Trace}
                    TWriteLnInt( Trace_File, 'Initialize: Unknown version 6.', Minor );
                   {$EndIf}
                   { As of 2022, this could be any windows version from 8.0 to 11.0 }
                  End;
              End; {case}
            End;
          7 .. 11:
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Windows ', Major );
             {$EndIf}
            End;
          else { Undefined according to microsoft website }
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize: Unknown windows version:', Major );
             {$EndIf}
             {$IfDef ErrorDialog}
              Error_Dialog( 'FastMath.Initialize: Unknown Windows version', Major );
             {$EndIf}
            End;
        End; {case}
       {$EndIf} {Win}

       {$IfDef Linux}
        Case Major of
        0..1: { Not tested, but... not taking any chances either }
          Begin
            Use_AVX := False;
            Use_SSE := False;
            Use_3DNow := False;
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Initialize: Kernel version 1' );
           {$EndIf}
          End;
        2: { Kernal versions 2 appears to identify fine with SSE code }
          Begin
           { but just in case }
            Case Minor of
              0 .. 6:
                Use_AVX := False;
              else
                Use_AVX := True;
            End; {case}
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Initialize: Kernel version 2' );
           {$EndIf}
          End;
        3: { Kernel versions 3 appears to work fine with All SSE and AVX features }
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Initialize: Kernel version 3' );
           {$EndIf}
          End;
        4: { Kernel versions 4 appears to work fine }
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Initialize: Kernel version 4' );
           {$EndIf}
          End;
        5: { Kernel versions 5 appears to work fine }
          Begin
           {$IfDef Trace}
            TWriteLn( Trace_File, 'Initialize: Kernel version 5' );
           {$EndIf}
          End;
        else { Should work fine with future releases }
          Begin
           {$IfDef Trace}
            TWriteLnInt( Trace_File, 'Initialize: Kernel version', Major );
           {$EndIf}
          End;
        End; {case}
       {$EndIf} {Lnx}

       { FMA only works when AVX is possible }
        Use_FMA := Use_AVX and Use_FMA;
       { Get the CPU type }
        My_Processor := Get_CPU_Type;
        Case My_Processor of
          i8086: {16-bit processor}
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 8088/8068' );
             {$EndIf}
            End;
          i80286: {16 bit processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 80286' );
             {$EndIf}
            End;
          i80386: {32 bit processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 80386' );
             {$EndIf}
            End;
          i80486: {32 bit processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 80486' );
             {$EndIf}
            End;
          Pentium: {32 bit processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 80586/Pentium' );
             {$EndIf}
            End;
          PentiumMmx: {32 bit + mmx processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 80686/Pentium w/mmx' );
             {$EndIf}
            End;
          Pentium2: {32 bit + mmx processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is Pentium II' );
             {$EndIf}
            End;
          x86w3DNow: {32 bit + 3D-Now processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 3D-Now enhanced' );
             {$EndIf}
            End;
          X86x64: {64 bit processor }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 64 bit' );
             {$EndIf}
            End;
          X86x64Mmx: {64 bit processor with MMX}
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 64 bit enhanced with MMX' );
             {$EndIf}
            End;
          X86x64Mmx3DNow: {64 bit processor with MMX & 3D-Now }
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 64 bit enhanced with MMX & 3D-Now' );
             {$EndIf}
            End;
          ArmV4..ArmV7EM:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is Arm processor' );
             {$EndIf}
            End;
          ArmV80A..ArmMax:
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize - processor is 64 bit Arm processor' );
             {$EndIf}
            End;
          else
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize - processor is unknown', My_Processor );
             {$EndIf}
            End;
        End; {case}

       {$IfDef Arm}
        If Right_Alignment and ( ( Has_FPU and Use_FPA ) or ( ( Has_VFP > 0 ) and Use_VFP ) )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize: Using coprocessor code' );
             {$EndIf}
             {$IfDef FreePascal}
              Absolute_Value := @Absolute_Value_Coprocessor;
             {$Else}
              Absolute_Value := Absolute_Value_Coprocessor;
             {$EndIf} {FP}
              Case SizeOf( My_Real_Type ) of
                4: { Single }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Using Single size' );
                   {$EndIf}
                   {$IfDef FreePascal}
                    Cap := @Cap_Single;
                    Same := @Same_Single;
                    Divide := @Divide_Single;
                    Multiply := @Multiply_Single;
                    Vector_Add := @Vector_Add_Single;
                    Make_Vector := @Make_Vector_Single;
                    Dot_Product := @Dot_Product_Single;
                    Vector_Scale := @Vector_Scale_Single;
                    Cross_Product := @Cross_Product_Single;
                    Vector_Subtract := @Vector_Subtract_Single;
                    Matrix_Multiply := @Matrix_Multiply_Single;
                    Vector_Multiply := @Vector_Multiply_Single;
                    Float_To_Integer := @Float_To_Integer_Single;
                    Vector_Magnitude := @Vector_Magnitude_Single;
                    Vector_Magnitude2 := @Vector_Magnitude2_Single;
                   {$Else}
                    Unfinished.
                   {$EndIf} {FP}
                    If ( Has_VFP > 0 ) and Use_VFP
                      then
                        Begin
                         { Attempt to set the system to do vectors }
                          My_Result := Set_For_Vector( 4, 1 );
                         { Check the setup }
                          If ( My_Result = 0 ) and Set_Up_For_Vectors
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLn( Trace_File, 'Initialize: Setting up for vector use!' );
                               {$EndIf}
                                Using_VFP_Vectors := True;
                               {$IfDef FreePascal}
                                Divide := @Divide_VFP_Single;
                                Multiply := @Multiply_VFP_Single;
                                Vector_Add := @Vector_Add_VFP_Single;
                                Dot_Product := @Dot_Product_VFP_Single;
                                Make_Vector := @Make_Vector_VFP_Single;
                                Vector_Scale := @Vector_Scale_VFP_Single;
                                Absolute_Value := @Absolute_Value_VFP_Single;
                                Matrix_Multiply := @Matrix_Multiply_VFP_Single;
                                Vector_Subtract := @Vector_Subtract_VFP_Single;
                                Vector_Multiply := @Vector_Multiply_VFP_Single;
                                Vector_Magnitude := @Vector_Magnitude_VFP_Single;
                                Vector_Magnitude2 := @Vector_Magnitude2_VFP_Single;
                               {$Else}
                                Unfinished.
                               {$EndIf}
                              End;
                        End;
                   { Attempting to set the system to use NEON extentions }
                    If Use_Neon and Has_NEON
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using VFP/NEON extentions!' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Cap := @Cap_Neon_Single;
                          Same := @Same_Neon_Single;
                          Divide := @Divide_Neon_Single;
                          Multiply := @Multiply_Neon_Single;
                          Vector_Add := @Vector_Add_Neon_Single;
                          Dot_Product := @Dot_Product_Neon_Single;
                          Make_Vector := @Make_Vector_Neon_Single;
                          Vector_Scale := @Vector_Scale_Neon_Single;
                          Absolute_Value := @Absolute_Value_Neon_Single;
                          Vector_Subtract := @Vector_Subtract_Neon_Single;
                          Vector_Multiply := @Vector_Multiply_Neon_Single;
                          Matrix_Multiply := @Matrix_Multiply_Neon_Single;
                          Float_To_Integer := @Float_To_Integer_Neon_Single;
                          Vector_Magnitude := @Vector_Magnitude_Neon_Single;
                          Vector_Magnitude2 := @Vector_Magnitude2_Neon_Single;
                         {$Else}
                          Unfinished.
                         {$EndIf}
                        End
                      else
                        Use_Neon := False;
                  End;
                8: {Double}
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Using Double size' );
                   {$EndIf}
                   {$IfDef FreePascal}
                    Cap := @Cap_Double;
                    Same := @Same_Double;
                    Divide := @Divide_Double;
                    Multiply := @Multiply_Double;
                    Vector_Add := @Vector_Add_Double;
                    Make_Vector := @Make_Vector_Double;
                    Dot_Product := @Dot_Product_Double;
                    Vector_Scale := @Vector_Scale_Double;
                    Cross_Product := @Cross_Product_Double;
                    Vector_Subtract := @Vector_Subtract_Double;
                    Matrix_Multiply := @Matrix_Multiply_Double;
                    Vector_Multiply := @Vector_Multiply_Double;
                    Float_To_Integer := @Float_To_Integer_Double;
                    Vector_Magnitude := @Vector_Magnitude_Double;
                    Vector_Magnitude2 := @Vector_Magnitude2_Double;
                   {$Else}
                    Unfinished.
                   {$EndIf} {FP}
                    If ( Has_VFP > 0 ) and Use_VFP
                      then
                        Begin
                         { Attempt to set the system to do vectors }
                          My_Result := Set_For_Vector( 4, 1 );
                         { Check the setup }
                          If ( My_Result = 0 ) and Set_Up_For_Vectors
                            then
                              Begin
                               {$IfDef Trace}
                                TWriteLn( Trace_File, 'Initialize: Setting up for vector use!' );
                               {$EndIf}
                                Using_VFP_Vectors := True;
                               {$IfDef FreePascal}
                                Divide := @Divide_VFP_Double;
                                Multiply := @Multiply_VFP_Double;
                                Vector_Add := @Vector_Add_VFP_Double;
                                Make_Vector := @Make_Vector_VFP_Double;
{Slow}                          Dot_Product := @Dot_Product_VFP_Double;
                                Vector_Scale := @Vector_Scale_VFP_Double;
                                Absolute_Value := @Absolute_Value_VFP_Double;
                                Matrix_Multiply := @Matrix_Multiply_VFP_Double;
                                Vector_Subtract := @Vector_Subtract_VFP_Double;
                                Vector_Multiply := @Vector_Multiply_VFP_Double;
                                Vector_Magnitude := @Vector_Magnitude_VFP_Double;
                                Vector_Magnitude2 := @Vector_Magnitude2_VFP_Double;
                               {$Else}
                                Unfinished.
                               {$EndIf}
                              End;
                        End;
                   {$IfDef Arm64}
                   { Attempting to set the system to use NEON extentions }
                    If Use_Neon and Has_NEON
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using VFP/NEON extentions!' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Cap := @Cap_Neon_Double;
(* Too slow to use --     Same := @Same_Neon_Double; *)
                          Divide := @Divide_Neon_Double;
                          Multiply := @Multiply_Neon_Double;
                          Vector_Add := @Vector_Add_Neon_Double;
                          Make_Vector := @Make_Vector_Neon_Double;
                          Dot_Product := @Dot_Product_Neon_Double;
                          Vector_Scale := @Vector_Scale_Neon_Double;
                          Absolute_Value := @Absolute_Value_Neon_Double;
                          Vector_Subtract := @Vector_Subtract_Neon_Double;
                          Vector_Multiply := @Vector_Multiply_Neon_Double;
                          Float_To_Integer := @Float_To_Integer_Neon_Double;
                          Vector_Magnitude := @Vector_Magnitude_Neon_Double;
                          Vector_Magnitude2 := @Vector_Magnitude2_Neon_Double;
                         {$Else}
                          Unfinished.
                         {$EndIf}
                        End
                      else
                        Use_Neon := False;
                    If ( Has_SVE > 0 ) and Use_SVE
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SVE extentions.' );
                         {$EndIf}
{Unfinished}
                        End;
                   {$EndIf} {Arm64}
                  End;
                else
                  Begin
                   { Do nothing and use the default routines }
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Using default size' );
                   {$EndIf}
                    Use_FPA := False;
                    Use_VFP := False;
                    Use_Neon := False;
                  End;
              End; {case}
            End;
       {$Else}
        If Test8087 <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize: Using coprocessor code' );
             {$EndIf}
             {$IfDef FreePascal}
              Absolute_Value := @Absolute_Value_Coprocessor;
             {$Else}
              Absolute_Value := Absolute_Value_Coprocessor;
             {$EndIf} {FP}
              Case SizeOf( My_Real_Type ) of
                4: { Single }
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Using Single size' );
                   {$EndIf}
                   {$IfDef FreePascal}
                    Cap := @Cap_Single;
                    Same := @Same_Single;
                    Divide := @Divide_Single;
                    Multiply := @Multiply_Single;
                    Vector_Add := @Vector_Add_Single;
                    Make_Vector := @Make_Vector_Single;
                    Dot_Product := @Dot_Product_Single;
                    Vector_Scale := @Vector_Scale_Single;
                    Cross_Product := @Cross_Product_Single;
                    Vector_Subtract := @Vector_Subtract_Single;
                    Matrix_Multiply := @Matrix_Multiply_Single;
                    Vector_Multiply := @Vector_Multiply_Single;
                    Float_To_Integer := @Float_To_Integer_Single;
                    Vector_Magnitude := @Vector_Magnitude_Single;
                    Vector_Magnitude2 := @Vector_Magnitude2_Single;
                   {$Else}
                    Cap := Cap_Single;
                    Same := Same_Single;
                    Divide := Divide_Single;
                    Multiply := Multiply_Single;
                    Vector_Add := Vector_Add_Single;
                    Make_Vector := Make_Vector_Single;
                    Dot_Product := Dot_Product_Single;
                    Vector_Scale := Vector_Scale_Single;
                    Cross_Product := Cross_Product_Single;
                    Vector_Subtract := Vector_Subtract_Single;
                    Matrix_Multiply := Matrix_Multiply_Single;
                    Vector_Multiply := Vector_Multiply_Single;
                    Float_To_Integer := Float_To_Integer_Single;
                    Vector_Magnitude := Vector_Magnitude_Single;
                    Vector_Magnitude2 := Vector_Magnitude2_Single;
                   {$EndIf} {FP}
                    If Has_3DNow and Use_3DNow { Processor with 3D-now extentions }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using 3DNow extentions' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Vector_Add := @Vector_Add_3DNow_Single;
                          Make_Vector := @Make_Vector_3DNow_Single;
                          Dot_Product := @Dot_Product_3DNow_Single;
                          Vector_Scale := @Vector_Scale_3DNow_Single;
                          Cross_Product := @Cross_Product_3DNow_Single;
                          Vector_Subtract := @Vector_Subtract_3DNow_Single;
                          Matrix_Multiply := @Matrix_Multiply_3DNow_Single;
                          Vector_Multiply := @Vector_Multiply_3DNow_Single;
                          Vector_Magnitude := @Vector_Magnitude_3DNow_Single;
                          Vector_Magnitude2 := @Vector_Magnitude2_3DNow_Single;
                         {$Else}
                          Vector_Add := Vector_Add_3DNow_Single;
                          Make_Vector := Make_Vector_3DNow_Single;
                          Dot_Product := Dot_Product_3DNow_Single;
                          Vector_Scale := Vector_Scale_3DNow_Single;
                          Cross_Product := Cross_Product_3DNow_Single;
                          Vector_Subtract := Vector_Subtract_3DNow_Single;
                          Matrix_Multiply := Matrix_Multiply_3DNow_Single;
                          Vector_Multiply := Vector_Multiply_3DNow_Single;
                          Vector_Magnitude := Vector_Magnitude_3DNow_Single;
                          Vector_Magnitude2 := Vector_Magnitude2_3DNow_Single;
                         {$EndIf} {FP}
                        End;
                    If ( Has_SSE > 0 ) and Use_SSE { Processor with SSE level 1 or higher }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 1' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Cap := @Cap_SSE_Single;
                          Same := @Same_SSE_Single;
                          Multiply := @Multiply_SSE_Single;
                          Make_Vector := @Make_Vector_SSE_Single;
                          Vector_Subtract := @Vector_Subtract_SSE_Single;
                         {$Else}
                          Cap := Cap_SSE_Single;
                          Same := Same_SSE_Single;
                          Multiply := Multiply_SSE_Single;
                          Make_Vector := Make_Vector_SSE_Single;
                          Vector_Subtract := Vector_Subtract_SSE_Single;
                         {$EndIf} {FP}
                        End;
                    If ( Has_SSE > 1 ) and Use_SSE { Processor with SSE level 2 or higher }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 2' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Divide := @Divide_SSE_Single;
                          Vector_Add := @Vector_Add_SSE_Single;
                          Vector_Scale := @Vector_Scale_SSE_Single;
                          Cross_Product := @Cross_Product_SSE_Single;
                          Matrix_Multiply := @Matrix_Multiply_SSE_Single;
                          Vector_Multiply := @Vector_Multiply_SSE_Single;
                          Float_To_Integer := @Float_To_Integer_SSE_Single;
                         {$Else}
                          Divide := Divide_SSE_Single;
                          Vector_Add := Vector_Add_SSE_Single;
                          Vector_Scale := Vector_Scale_SSE_Single;
                          Cross_Product := Cross_Product_SSE_Single;
                          Matrix_Multiply := Matrix_Multiply_SSE_Single;
                          Vector_Multiply := Vector_Multiply_SSE_Single;
                          Float_To_Integer := Float_To_Integer_SSE_Single;
                         {$EndIf} {FP}
                        End;
                    If ( Has_SSE > 2 ) and Use_SSE { Processor with SSE level 3 or higher }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 3' );
                         {$EndIf}
                        End;
                    If ( Has_SSE > 3 ) and Use_SSE { Processor with SSE level 4 or higher }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 4' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Dot_Product := @Dot_Product_SSE_Single;
                          Vector_Magnitude := @Vector_Magnitude_SSE_Single;
                          Vector_Magnitude2 := @Vector_Magnitude2_SSE_Single;
                         {$Else}
                          Dot_Product := Dot_Product_SSE_Single;
                          Vector_Magnitude := Vector_Magnitude_SSE_Single;
                          Vector_Magnitude2 := Vector_Magnitude2_SSE_Single;
                         {$EndIf} {FP}
                        End;
                    If ( Has_AVX > 0 ) and Use_AVX { Processor with AVX level 1 }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using AVX extentions, level 1' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Absolute_Value := @Absolute_Value_AVX_Single;
                         {$Else}
                          Absolute_Value := Absolute_Value_AVX_Single;
                         {$EndIf} {FP}
                        End;
                    If ( Has_AVX > 1 ) and Use_AVX { Processor with AVX level 2 }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using AVX extentions, level 2' );
                         {$EndIf}
(* Don't bother, won't run any faster than SSE routine
                         {$IfDef FreePascal}
                          Vector_Scale := @Vector_Scale_AVX_Single;
                         {$Else}
                          Vector_Scale := Vector_Scale_AVX_Single;
                         {$EndIf} {FP}
*)
                        End;
                    If ( Has_FMA > 0 ) and Use_FMA { Processor with FMA level 1 }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using FMA extentions, level 1' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Matrix_Multiply := @Matrix_Multiply_FMA_Single;
                          Vector_Multiply := @Vector_Multiply_FMA_Single;
                         {$Else}
                          Matrix_Multiply := Matrix_Multiply_FMA_Single;
                          Vector_Multiply := Vector_Multiply_FMA_Single;
                         {$EndIf}
                        End;
                  End;
                8: {SizeOf(Double)}
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Using Double size' );
                   {$EndIf}
                   {$IfDef FreePascal}
                    Cap := @Cap_Double;
                    Same := @Same_Double;
                    Divide := @Divide_Double;
                    Multiply := @Multiply_Double;
                    Vector_Add := @Vector_Add_Double;
                    Make_Vector := @Make_Vector_Double;
                    Dot_Product := @Dot_Product_Double;
                    Vector_Scale := @Vector_Scale_Double;
                    Cross_Product := @Cross_Product_Double;
                    Vector_Subtract := @Vector_Subtract_Double;
                    Matrix_Multiply := @Matrix_Multiply_Double;
                    Vector_Multiply := @Vector_Multiply_Double;
                    Float_To_Integer := @Float_To_Integer_Double;
                    Vector_Magnitude := @Vector_Magnitude_Double;
                    Vector_Magnitude2 := @Vector_Magnitude2_Double;
                   {$Else}
                    Cap := Cap_Double;
                    Same := Same_Double;
                    Divide := Divide_Double;
                    Multiply := Multiply_Double;
                    Vector_Add := Vector_Add_Double;
                    Make_Vector := Make_Vector_Double;
                    Dot_Product := Dot_Product_Double;
                    Vector_Scale := Vector_Scale_Double;
                    Cross_Product := Cross_Product_Double;
                    Vector_Subtract := Vector_Subtract_Double;
                    Matrix_Multiply := Matrix_Multiply_Double;
                    Vector_Multiply := Vector_Multiply_Double;
                    Float_To_Integer := Float_To_Integer_Double;
                    Vector_Magnitude := Vector_Magnitude_Double;
                    Vector_Magnitude2 := Vector_Magnitude2_Double;
                   {$EndIf} {FP}
                    If ( Has_SSE > 0 ) and Use_SSE { Processor with SSE level 1 or higher }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 1' );
                         {$EndIf}
                        End;
                    If ( Has_SSE > 1 ) and Use_SSE { Processor with SSE level 2 or higher }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 2' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Cap := @Cap_SSE_Double;
                          Same := @Same_SSE_Double;
                          Divide := @Divide_SSE_Double;
                          Multiply := @Multiply_SSE_Double;
                          Vector_Add := @Vector_Add_SSE_Double;
                          Make_Vector := @Make_Vector_SSE_Double;
                          Cross_Product := @Cross_Product_SSE_Double;
                          Vector_Subtract := @Vector_Subtract_SSE_Double;
                          Float_To_Integer := @Float_To_Integer_SSE_Double;
                         {$Else}
                          Cap := Cap_SSE_Double;
                          Same := Same_SSE_Double;
                          Divide := Divide_SSE_Double;
                          Multiply := Multiply_SSE_Double;
                          Vector_Add := Vector_Add_SSE_Double;
                          Make_Vector := Make_Vector_SSE_Double;
                          Cross_Product := Cross_Product_SSE_Double;
                          Vector_Subtract := Vector_Subtract_SSE_Double;
                          Float_To_Integer := Float_To_Integer_SSE_Double;
                         {$EndIf} {FP}
                        End;
                    If ( Has_SSE > 2 ) and Use_SSE { Processor with SSE level 3 or higher }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 3' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Vector_Scale := @Vector_Scale_SSE_Double;
                          Matrix_Multiply := @Matrix_Multiply_SSE_Double;
                          Vector_Multiply := @Vector_Multiply_SSE_Double;
                         {$Else}
                          Vector_Scale := Vector_Scale_SSE_Double;
                          Matrix_Multiply := Matrix_Multiply_SSE_Double;
                          Vector_Multiply := Vector_Multiply_SSE_Double;
                         {$EndIf}
                        End;
                    If ( Has_SSE > 3 ) and Use_SSE { Processor with SSE level 4 extentions }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using SSE extentions, level 4' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Dot_Product := @Dot_Product_SSE_Double;
                          Vector_Magnitude := @Vector_Magnitude_SSE_Double;
                          Vector_Magnitude2 := @Vector_Magnitude2_SSE_Double;
                         {$Else}
                          Dot_Product := Dot_Product_SSE_Double;
                          Vector_Magnitude := Vector_Magnitude_SSE_Double;
                          Vector_Magnitude2 := Vector_Magnitude2_SSE_Double;
                         {$EndIf}
                        End;
                    If ( Has_AVX > 0 ) and Use_AVX { Processor with AVX level 1 }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using AVX extentions, level 1' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Cap := @Cap_AVX_Double;
                          Same := @Same_AVX_Double;
                          Divide := @Divide_AVX_Double;
                          Multiply := @Multiply_AVX_Double;
                          Vector_Add := @Vector_Add_AVX_Double;
                          Make_Vector := @Make_Vector_AVX_Double;
                          Vector_Scale := @Vector_Scale_AVX_Double;
                          Absolute_Value := @Absolute_Value_AVX_Double;
                          Vector_Subtract := @Vector_Subtract_AVX_Double;
                          Matrix_Multiply := @Matrix_Multiply_AVX_Double;
                          Float_To_Integer := @Float_To_Integer_AVX_Double;
                          Vector_Magnitude := @Vector_Magnitude_AVX_Double;
                          Vector_Magnitude2 := @Vector_Magnitude2_AVX_Double;
                         {$Else}
                          Cap := Cap_AVX_Double;
                          Same := Same_AVX_Double;
                          Divide := Divide_AVX_Double;
                          Multiply := Multiply_AVX_Double;
                          Vector_Add := Vector_Add_AVX_Double;
                          Make_Vector := Make_Vector_AVX_Double;
                          Vector_Scale := Vector_Scale_AVX_Double;
                          Absolute_Value := Absolute_Value_AVX_Double;
                          Vector_Subtract := Vector_Subtract_AVX_Double;
                          Matrix_Multiply := Matrix_Multiply_AVX_Double;
                          Float_To_Integer := Float_To_Integer_AVX_Double;
                          Vector_Magnitude := Vector_Magnitude_AVX_Double;
                          Vector_Magnitude2 := Vector_Magnitude2_AVX_Double;
                         {$EndIf}
                        End;
                    If ( Has_AVX > 1 ) and Use_AVX { Processor with AVX level 2 }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using AVX extentions, level 2' );
                         {$EndIf}
                         {$IfDef FreePascal}
                         {$Else}
                         {$EndIf}
                        End;
                    If ( Has_FMA > 0 ) and Use_FMA { Processor with FMA level 1 }
                      then
                        Begin
                         {$IfDef Trace}
                          TWriteLn( Trace_File, 'Initialize: Using FMA extentions, level 1' );
                         {$EndIf}
                         {$IfDef FreePascal}
                          Vector_Multiply := @Vector_Multiply_FMA_Double;
                          Matrix_Multiply := @Matrix_Multiply_FMA_Double;
                         {$Else}
                          Vector_Multiply := Vector_Multiply_FMA_Double;
                          Matrix_Multiply := Matrix_Multiply_FMA_Double;
                         {$EndIf}
                        End;
                  End;
                10: {SizeOf(Extended)}
                  Begin
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Using extended size' );
                   {$EndIf}
                   {$IfDef FreePascal}
                    Cap := @Cap_Extended;
                    Same := @Same_Extended;
                    Divide := @Divide_Extended;
                    Multiply := @Multiply_Extended;
                    Vector_Add := @Vector_Add_Extended;
                    Make_Vector := @Make_Vector_Extended;
                    Dot_Product := @Dot_Product_Extended;
                    Vector_Scale := @Vector_Scale_Extended;
                    Cross_Product := @Cross_Product_Extended;
                    Vector_Subtract := @Vector_Subtract_Extended;
                    Matrix_Multiply := @Matrix_Multiply_Extended;
                    Vector_Multiply := @Vector_Multiply_Extended;
                    Float_To_Integer := @Float_To_Integer_Extended;
                    Vector_Magnitude := @Vector_Magnitude_Extended;
                    Vector_Magnitude2 := @Vector_Magnitude2_Extended;
                   {$Else}
                    Cap := Cap_Extended;
                    Same := Same_Extended;
                    Divide := Divide_Extended;
                    Multiply := Multiply_Extended;
                    Vector_Add := Vector_Add_Extended;
                    Make_Vector := Make_Vector_Extended;
                    Dot_Product := Dot_Product_Extended;
                    Vector_Scale := Vector_Scale_Extended;
                    Cross_Product := Cross_Product_Extended;
                    Vector_Subtract := Vector_Subtract_Extended;
                    Matrix_Multiply := Matrix_Multiply_Extended;
                    Vector_Multiply := Vector_Multiply_Extended;
                    Float_To_Integer := Float_To_Integer_Extended;
                    Vector_Magnitude := Vector_Magnitude_Extended;
                    Vector_Magnitude2 := Vector_Magnitude2_Extended;
                   {$EndIf} {FP}
                  End;
                else
                  Begin
                   { Do nothing and use the default routines }
                   {$IfDef Trace}
                    TWriteLn( Trace_File, 'Initialize: Using default size' );
                   {$EndIf}
                  End;
              End; {case}
            End;
       {$EndIf} {Arm}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if necessary.
    Initialize the unit variables and
    tests the processor.  Makes the
    necessary adjustments to optimize
    the system.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'FastMath starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'FastMath.Txt', 'Unit starting' );
   {$EndIf}
   { Verify that these two structures are identical in size }
    If SizeOf( Matrix_4x4 ) <> SizeOf( Remap_Matrix )
      then
        Begin
         {$IfDef Trace}
          TDoneInt( Trace_File, 'Integer size error!', Bad_Length );
         {$EndIf}
         {$IfDef ErrorDialog}
          Severe_Error_Dialog( 'FastMath: Integer size error!', Bad_Length );
         {$EndIf}
          RunError( Bad_Length );
        End;
   { Test the structures for compatibility }
    Test_Matrix;
   { Initialze the unit }
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'FastMath started' );
   {$EndIf}
  End.


