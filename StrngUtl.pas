(*****************************************************************************

  String utilities
    Unit version 2.71

  This unit holds several procedures which involve the use of strings.

  Purpose:
    This unit holds a collection of procedures and functions which perform
    operations on strings or generate strings as output.

  How it works:
    Get Time & Get Date  - Gets system values and converts them into
                           readable strings for output.
    Write Out Number     - Converts any integer into a readable string.
    Remove Blanks        - Removes unwanted blanks from the string.
    Spread Out String    - Combines both left and right justification.
    Comma a String       - Adds commas (or Delimiters) to a string of numbers.
    Add, Subtract, Mod,
    Multiply, Divide     - Performs mathematical functions on numbers
                           represented by strings

  Features:
    Mathematical functions can support integers limited only by the size of
      the strings.  This allows very large integer variables.
    Write out number supports integers up to the maximum size of long
      integers.
    Routines optimized for speed and simplicity.
    Thread safe, but does not lock memory areas.

  Limitations:
    Mathematics does not support scientific exponents.
    Can only process strings up to the maximum string length.
    Due to methods, mathematics may perform slowly for large strings.

  Versions:
    1.00 - Original version.
    2.00 - Optimized the number to text conversion routines.
    2.10 - Added the Expand and Center procedures.
    2.11 - Optimized Remove_All_Blanks to work faster.
    2.20 - Updated unit to allow for alternate country formats.
    2.21 - Added coding to compile under Speed Pascal/2.
    2.30 - Updated code to support Virtual Pascal
    2.31 - Updated code to support Free Pascal.
    2.32 - Updated code for better error handling.
    2.33 - Updated code for new Free Pascal compilers.
    2.34 - Updated code for Delphi compiler & fixed Time bug.
    2.35 - Updated code for Windows64.
    2.40 - Added several functions to consolidate routines.
    2.50 - Added trace code and updated routines.
    2.51 - Added 64 bit assembler routines for addition & subtraction.
    2.52 - Minor tweaks to reduce code size & added ARM alpha code.
    2.60 - Consolidated code from other units to this unit.
    2.61 - Fixed some Arm32 assembler code & added Arm64 alpha code.
    2.70 - Added new routine to remove blanks from end of string.
    2.71 - Added Get_Time2 to return time in more compact form.

  Compilers:
    Turbo Pascal versions 4+
    Speed Pascal/2 versions 1.5+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.4+
    Sibyl versions 2+
    Delphi versions 4+

  Systems:
    BeOS (Intel)
    Haiku (32/64)
    IBM OS/2, EComstation
    Linux ARM(32/64), Intel(32/64)
    MDOS, MS-DOS, PC-DOS
    Windows (32/64)

  Dedication:
    In the memory of my grandfather Armand.  RIP.

  Copyright
    2021-2024, 2019, 2017, 2015, 2002, 1996, 1992, 1989 by Paul Renaud.

  Permission to use, copy, modify, distribute, and sell this software and
  it's documentation for any purpose is hereby granted without fee, provided
  that the above copyright notice appear in all copies.

  The above copyright notice and this permission notice shall be included in
  all copies or substantial portions of the Software.

  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.  IN NO EVENT SHALL
  THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER
  IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
  CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

*****************************************************************************)

Unit StrngUtl;

 { Determine which compilers is doing the build.}
  {$I Compiler}

  Interface

   {$IfDef TurboPascal}
    {$F+,O+}  { Set unit up for overlay }
   {$EndIf}

    Uses
     {$IfDef OS2}
     {$IfDef SpeedPascal}
      BseDOS,
      BseErr,
     {$EndIf} {SP}
     {$IfDef VirtualPascal}
      OS2Base,
     {$EndIf} {VP}
     {$IfDef FreePascal}
      DOSCalls,
     {$EndIf} {FP}
     {$EndIf} {OS/2}
     {$IfDef Delphi}
      SimDOS;
     {$Else}
      DOS;
     {$EndIf}

   {$IfDef Delphi}
    Type
     { We want integer to be 16 bits in length }
      Integer = SmallInt;
   {$EndIf}

(***************************************

  American only

    This constant is defined to allow
    the programmer to override the
    enhancement to this unit that was
    introduced with version 1.2.  Set to
    true to override.

***************************************)

    Const
      American_Only = False;

(***************************************

  Procedure:  Get the date.

    This procedure gets the data from
    the system and returns it as a
    readable string.

    Example:
      If date is 1-2-1990
      Procedure returns
        'Tuesday, January Second,
         Nineteen Hundred and Ninety'

***************************************)

    Procedure Get_Date( Var Data: String );

(***************************************

  Procedure:  Get the time.

    This procedure gets the time from
    the system and returns it as a
    readable string.

    Example:
      If time is 2:30 PM
      Procedure returns 'Two Thirty PM'

***************************************)

    Procedure Get_Time( Var Data: String );

(***************************************

  Procedure:  Get the time 2.

    This procedure gets the time from
    the system and returns it as a
    compact number string.

    Example:
      2:30:10 PM

***************************************)

    Procedure Get_Time2( Var Data: String );

(***************************************

  Function:  Write out the number.

    This function takes the number and
    returns it as a readable string.

    Example:
      If number is 189458596
      Function returns
        'One Hundred Eighty Nine
         Million, Four Hundred Fifty
         Eight Thousand, Five Hundred
         and Ninety Six'

***************************************)

    Function Write_Out_Number( Number: LongInt ): String;

(*************************************************

  Procedure:  Remove all blanks from string.

    This procedure takes any string and removes
    all spaces, #32, from that string.

*************************************************)

    Procedure Remove_All_Blanks( Var Data: String );

(*************************************************

  Procedure:  Remove double blanks from string.

    This procedure takes any string and removes
    all consecutive spaces from that string
    replacing them with single spaces.

*************************************************)

    Procedure Remove_Double_Blanks( Var Data: String );

(***************************************

  Procedure:  Spread out the string.

    This procedure takes a data string
    and spreads it out evenly to fit the
    size by adding spaces internally.

***************************************)

    Procedure Spread_Out_String( Var Data: String; Size: Byte );

(***************************************

  Procedure:  Comma the string.

    This procedure takes a number string
    and adds comma or the country
    specific separator to put it in a
    standard numerical form.

***************************************)

    Procedure Comma_The_String( Var Data: String );

(***************************************

  Procedure:  Capitalize the string.

    This procedure takes a alphanumeric
    string and changes all the small
    letters into capitals.

***************************************)

    Procedure Capitalize( Var Data: String );

(***************************************

  Function:  Add integer strings.

    This function takes two strings
    representing numerical integers and
    adds them together returning a third
    string with the result.

***************************************)

    Function Add_Integer_String( Number1, Number2: String ): String;

(***************************************

  Function:  Subtract integer strings.

    This function takes two strings
    representing numerical integers and
    subtracts the second from the first
    returning a third string with the
    result.

***************************************)

    Function Subtract_Integer_String( Number1, Number2: String ): String;

(***************************************

  Function:  Multiply integer strings.

    This function takes two strings
    representing numerical integers and
    multiplies them together returning a
    third string with the result.

***************************************)

    Function Multiply_Integer_String( Number1, Number2: String ): String;

(***************************************

  Function:  Divide integer strings.

    This function takes two strings
    representing numerical integers and
    divides the second from the first
    returning a third string with the
    result.

***************************************)

    Function Divide_Integer_String( Number1, Number2: String ): String;

(***************************************

  Function:  Mod integer strings.

    This function takes two strings
    representing numerical integers and
    divides the second from the first,
    returning a third string with the
    remainder as a result.

***************************************)

    Function Mod_Integer_String( Number1, Number2: String ): String;

(***************************************

  Function:  Add real strings.

    This function takes two strings
    representing numerical floating
    point numbers and adds them
    together, returning a third string
    with the result.  It returns a
    result if successful, otherwise an
    empty string.

***************************************)

    Function Add_Real_String( Number1, Number2: String ): String;

(***************************************

  Function:  Subtract real strings.

    This function takes two strings
    representing numerical floating
    point numbers and subtracts the
    second from the first returning a
    third string with a result.  It
    returns a result if successful,
    otherwise an empty string.

***************************************)

    Function Subtract_Real_String( Number1, Number2: String ): String;

(***************************************

  Function:  Multiply real strings.

    This function takes two strings
    representing numerical floating
    point numbers and multiplies them
    together, returning a third string
    with a result.  It returns the
    result if successful, otherwise an
    empty string.

***************************************)

    Function Multiply_Real_String( Number1, Number2: String ): String;

(***************************************

  Function:  Divide real strings.

    This function takes two strings
    representing numerical floating
    point numbers and divides the second
    from the first, returning the result
    in the third string.  This function
    may take a long time to calculate
    the result depending on the given
    values and the processor's speed.
    This function returns a result if
    successful, otherwise an empty
    string.

***************************************)

    Function Divide_Real_String( Number1, Number2: String ): String;

(***************************************

  Function:  Expand.

    This function expands the given
    character to create a string of
    Width length.

***************************************)

    Function Expand( Data: Char; Width: Byte ): String;

(***************************************

  Function:  Center.

    This function returns a string
    containing the given string extended
    on both sides to fit the given
    Width.

***************************************)

    Function Center( Data: String; Width: Byte; Fill: Char ): String;

(***************************************

  Function:  Push to.

    This function returns a string
    extended with the Fill character to
    allow both given strings to fit the
    given limit.

***************************************)

    Function Push_To( Front, Back: String; Limit: Byte; Fill: Char ): String;

(***************************************

  Function:  To String.

    This function converts the integer
    value to a decimal string and
    returns it.

***************************************)

   {$IfNDef SpeedPascal}
    Function ToStr( Value: LongInt ): String;
   {$EndIf}

(***************************************

  Function:  To Hex String.

    This function converts the integer
    value to a hexidecimal string and
    returns it.

***************************************)

    Function ToHexStr( Value: LongInt ): String;

(***************************************

  Function:  To Bin String.

    This function converts the integer
    value to a Binary string and returns
    it.

***************************************)

    Function ToBinStr( Value: LongInt ): String;

(***************************************

  Procedure:  Remove Front Spaces.

    This routine removes the front
    spaces from a data string.

***************************************)

    Procedure Remove_Front_Spaces( Var Data: String );

(***************************************

  Procedure:  Remove trailing Spaces.

    This routine removes the trailing
    spaces from the string.

***************************************)

    Procedure Remove_Trailing_Spaces( Var Data: String );

(***************************************

  Function:  Hex value.

    This function takes a string of
    hexadecimal character and converts
    it into a number.  It returns zero
    in if successful, otherwise the
    offset where the failure occured.

***************************************)

    Function Hex_Value( Data: String; Var Value: Integer ): Word;

(***************************************

  Function:  Hex value long.

    This function takes a string of
    hexadecimal character and converts
    it into a number.  It returns zero
    if successful, otherwise the offset
    where the failure occured.

***************************************)

    Function Hex_Value_Long( Data: String; Var Value: LongInt ): Word;

{----------------------------------------------------------------------------}

  Implementation

   { Generates alternate code to speed processes up. ( Don't use in Delphi ) }
    {$Define Quick}

   { Generate additional debugging code }
    {$Define noTrace}

   { Undefine Intel16 for Turbo Pascal version 5 since we're using it for assembler code}
   {$IfDef TurboPascal}
    {$IfDef Ver50}
     {$UnDef Intel16}
    {$EndIf} {V50}
   {$EndIf} {TP}

   {$IfDef Delphi}
    {$UnDef Quick}
   {$EndIf}

    Uses
     {$IfDef FreePascal}
     {$IfDef Linux}
      CThreads,
     {$EndIf} {Lnx}
      SysUtils,
     {$EndIf} {FP}
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

   {$IfDef VirtualPascal}
    {$J+}  { Make constants changeable }
   {$EndIf}

    Const
      { These constants make converting numbers to strings faster. }
      Singles: packed Array[ 0 .. 19 ] of String[ 10 ] =
        ( '', 'One ', 'Two ', 'Three ', 'Four ', 'Five ', 'Six ', 'Seven ',
          'Eight ', 'Nine ', 'Ten ', 'Eleven ', 'Twelve ', 'Thirteen ',
          'Fourteen ', 'Fifteen ', 'Sixteen ', 'Seventeen ', 'Eighteen ',
          'Nineteen ' );
      Tens: packed Array[ 0 .. 9 ] of String[ 10 ] =
        ( '', '', 'Twenty ', 'Thirty ', 'Forty ', 'Fifty ',
          'Sixty ', 'Seventy ', 'Eighty ', 'Ninety ' );
      WeekDays: packed Array[ 0 .. 6 ] of String[ 11 ] =
        ( 'Sunday, ', 'Monday, ', 'Tuesday, ', 'Wednesday, ',
          'Thursday, ', 'Friday, ', 'Saturday, ' );
      Months: packed Array[ 1 .. 12 ] of String[ 12 ] =
        ( 'January ', 'February ', 'March ', 'April ', 'May ', 'June ',
          'July ', 'August ', 'September ', 'October ', 'November ', 'December ' );
      Days: packed Array[ 1 .. 31 ] of String[ 18 ] =
        ( 'First, ', 'Second, ', 'Third, ', 'Forth, ', 'Fifth, ', 'Sixth, ',
          'Seventh, ', 'Eighth, ', 'Ninth, ', 'Tenth, ', 'Eleventh, ',
          'Twelfth, ', 'Thirteenth, ', 'Fourteenth, ', 'Fifteenth, ',
          'Sixteenth, ', 'Seventeenth, ', 'Eighteenth, ', 'Nineteenth, ',
          'Twentieth, ', 'Twenty First, ', 'Twenty Second, ', 'Twenty Third, ',
          'Twenty Forth, ', 'Twenty Fifth, ', 'Twenty Sixth, ',
          'Twenty Seventh, ', 'Twenty Eighth, ', 'Twenty Ninth, ',
          'Thirtieth, ', 'Thirty First, ' );

     { These define common look up tables }
      Look_Up_Number: Array[ '0'..'9' ] of Byte = ( 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 );
      Look_Up_Letter: Array[ 'A'..'F' ] of Byte = ( 10, 11, 12, 13, 14, 15 );
      Look_Up_Letter2: Array[ 'a'..'f' ] of Byte = ( 10, 11, 12, 13, 14, 15 );

     { This defines a set of characters containing the numbers }
      Number_Set = [ '0' .. '9' ];

    Type
     { Sign variable type. }
      Sign = ( Positive, Negative );

     { These are defined for getting the country specific infomation from
       the DOS. - DO NOT CHANGE! }
      Z_String_2 = packed Array[ 1 .. 2 ] of Char;
      Z_String_5 = packed Array[ 1 .. 5 ] of Char;
      Country_Info = packed Record
                       Date_Format: Integer;
                       Case Byte of
                         0: ( Currency_Symbol_1,
                              Thousands_Separator_1,
                              Decimal_Separator_1: Z_String_2;
                              Extra_1: packed Array[ 1 .. 30 ] of Byte );
                         1: ( Currency_Symbol_2: Z_String_5;
                              Thousands_Separator_2,
                              Decimal_Separator_2: Z_String_2;
                              Date_Separator: Z_String_2;
                              Time_Separator: Z_String_2;
                              Currency_Symbol_Location,
                              Currency_Decimal_Places: Byte;
                              Time_format: Byte;
                              Extended_ASCII_Map: Pointer;
                              List_Separator: Z_String_2;
                              Extra_2: packed Array[ 1 .. 14 ] of Byte );
                     End;
     { This is used for speedPascal}
      Byte_Type = Record
                    Data: Byte;
                  End;

     {$IfDef OS2}
     {$IfDef VirtualPascal}
      LongWord = LongInt;
     {$EndIf} {VP}
     {$EndIf} {OS/2}

     {$IfDef MSDOS}
      Word_Type = Word;
     {$Else}
     {$IfDef SpeedPascal}
      Word_Type = LongWord;
     {$Else}
      Word_Type = Cardinal;
     {$EndIf} {SP}
     {$EndIf} {DOS}

    Var
     {$IfDef Trace}
      Trace_File: Trace_File_Type;
     {$EndIf}

     { These variable holds the country specific information. }
      Currency_Location: ( Before, After, Spaced_Before, Spaced_After );
      Time_Format: ( Hour_12, Hour_24 );
      Date_Format: ( American, European, Japanese );
      Currency_Symbol: String[ 4 ];
      Date_Separator,
      Time_Separator,
      List_Separator,
      Decimal_Separator,
      Thousands_Separator: Char;
      Currency_Decimal_Places: Byte;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert to byte.

    This function returns the byte value
    associated with the given string.

***************************************)

    Function Convert_To_Byte( Data: Char ): Byte;
     {$IfDef AMD64}
      Assembler;
      Asm
        Mov Al, Data
        And RAx, $F
      End;
     {$Else}
     {$IfDef Intel32}
      Assembler;
      Asm
        Mov Al, Data
        And EAx, $F
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Al, Data
        And Ax, $F
      End;
     {$Else}
      Const
        Title = 'Convert_To_Byte';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdRB R0, Data
          And R0, R0, #0xF
          StRB R0, __Result
        End [ 'R0' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdRB W0, Data
          And W0, W0, #0xF
          StRB W0, __Result
        End [ 'X0' ];
       {$Else}
        Convert_To_Byte := Byte( Data ) and $F;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Convert to char.

    This function converts the given
    byte to a character.

***************************************)

    Function Convert_To_Char( Data: Byte ): Char;
     {$IfDef AMD64}
      Assembler;
      Asm
        Mov Al, Data
        Or RAx, $30
      End;
     {$Else}
     {$IfDef Intel32 }
      Assembler;
      Asm
        Mov Al, Data
        Or EAx, $30
      End;
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        Mov Al, Data
        Or Ax, $30
      End;
     {$Else}
      Const
        Title = 'Convert_To_Char';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Asm
          LdRB R0, Data
          OrR R0, R0, #0x30
          StRB R0, __Result
        End [ 'R0' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdRB W0, Data
          OrR W0, W0, #0x30
          StRB W0, __Result
        End [ 'X0' ];
       {$Else}
        Convert_To_Char := Chr( Data or $30 );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add unit.

    This function adds the two numeric
    characters together and returns the
    result and the carry flag.

***************************************)

    Function Add_Units( Num1, Num2: Char; Var Carry: Byte ): Char;
     {$IfDef Intel32}
     {$IfDef Delphi}
      Begin
        Asm
          Push EDi
          Mov EDi, Carry
          MovZX EAx, Num1
          RCR Byte ptr [ EDi ], 1
          AdC Al, Num2
          AAA
          Or Al, $30
          Mov [ EDi ], Ah
          Mov Result, Al
          Pop EDi
        End;
      End;
     {$Else}
      Assembler;
      Asm
        Push EDi
        Mov EDi, Carry
        MovZX EAx, byte ptr Num1
       {$IfDef SpeedPascal}
        RCR [ EDi ].Byte_Type.Data, 1
       {$Else}
        RCR Byte ptr [ EDi ], 1
       {$EndIf} {SP}
        AdC Al, Num2
        AAA
        Or Al, $30
        Mov [ EDi ], Ah
        MovZX EAx, Al
        Pop EDi
      End;
     {$EndIf} {Del}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Carry          { Es:Di points to carry }
        XOr Ah, Ah             { Clear the upper part of Ax }
        Mov Al, Num1           { Al gets Number 1 }
        RCR Byte [ Es:Di ], 1  { Shift the carry bit into the flag }
        AdC Al, Num2           { Add Number 2 to Al with the carry flag }
        AAA                    { Adjust the result to an ASCII Character }
        Or Al, $30             { Finish the Ascii adjustment }
        Mov [ Es:Di ], Ah      { Store the carry result }
      End;                     { The result is returned in Al }
     {$Else}
      Const
        Title = 'Add_Units';
      Var
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
         { Hold := Convert_To_Byte( Num1 ) + Convert_To_Byte( Num2 ) + Carry }
          Mov EAx, $F
          Mov RSi, Carry
          Mov RBx, RAx
          And Al, Num1
          And Bl, Num2
          RCR byte [ RSi ], 1     { Shift the carry bit into the flags }
          AdC EAx, EBx            { Add Bl to Al with the carry flag }
         { Carry := Hold div 10 }
          Mov Dl, 10
          Div Dl
          Mov [ RSi ], Al
         { Add_Units := Convert_To_Char( Hold mod 10 ) }
          Or Ah, $30
          Mov @Result, Ah
        End [ 'RAx', 'RBx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Arm32}
        Asm
         (* Hold := Convert_To_Byte( Num1 ) + Convert_To_Byte( Num2 ) + Carry *)
          LdR R0, Carry
          LdRB R1, Num1
          LdRB R2, Num2
          LdRB R3, [ R0 ]
          And R1, R1, #0xF
          And R2, R2, #0xF
          ASRS R3, R3, #1
          AdC R1, R1, R2
          StRB R1, Hold
        End [ 'R0', 'R1', 'R2', 'R3' ];
        Carry := Hold div 10;
        Add_Units := Chr( ( Hold - ( Carry * 10 ) { mod 10 } ) or $30 );
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Hold := Convert_To_Byte( Num1 ) + Convert_To_Byte( Num2 ) + Carry *)
          LdR X0, Carry
          LdRB W1, Num1
          LdRB W2, Num2
          LdRB W3, [ X0 ]
          Mov W4, #10
          And W1, W1, #0xF
          And W2, W2, #0xF
          And W3, W3, #1
          Add W1, W1, W2
          Add W1, W1, W3
          StRB W1, Hold
         (* Carry := Hold div 10 *)
          UDiv W3, W1, W4
          StRB W3, [ X0 ]
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
        Add_Units := Chr( ( Hold - ( Carry * 10 ) { mod 10 } ) or $30 );
       {$Else}
        Hold := Convert_To_Byte( Num1 ) + Convert_To_Byte( Num2 ) + Carry;
        Carry := Hold div 10;
        Add_Units := Convert_To_Char( Hold mod 10 );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Subtract units.

    This function subtracts the second
    character from the first and returns
    the result and the borrow flag.

***************************************)

    Function Subtract_Units( Num1, Num2: Char; Var Borrow: Byte ): Char;
     {$IfDef Intel32}
     {$IfDef Delphi}
      Begin
        Asm
          Push EDi
          Mov EDi, Borrow
          MovZX EAx, byte ptr Num1
          RCR byte ptr [ EDi ], 1
          SbB Al, Num2
          AAS
          Or Al, $30
          Mov [ EDi ], Ah
          Mov Result, Al
          Pop EDi
        End;
      End;
     {$Else}
      Assembler;
      Asm
        Push EDi
        Mov EDi, Borrow
        MovZX EAx, byte ptr Num1
       {$IfDef SpeedPascal}
        RCR [ EDi ].Byte_Type.Data, 1
       {$Else}
        RCR byte ptr [ EDi ], 1
       {$EndIf} {SP}
        SbB Al, Num2
        AAS
        Or Al, $30
        Mov [ EDi ], Ah
        MovZX EAx, Al
        Pop EDi
      End;
     {$EndIf} {Delphi}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Borrow         { Es:Di points to Borrow }
        XOr Ah, Ah             { Clear the upper part of Ax }
        Mov Al, Num1           { Al gets Number 1 }
        RCR Byte [ Es:Di ], 1  { Shift the Borrow bit into the flag }
        SbB Al, Num2           { Subtract Number 2 from Al and the borrow flag }
        AAS                    { Adjust the result to an ASCii Character }
        Or Al, $30             { Finish the ASCII adjustment }
        Mov [ Es:Di ], Ah      { Store the Borrow result }
      End;                     { The result is returned in Al }
     {$Else}
      Const
        Title = 'Subtract_Units';
      Var
       {$IfDef Sibyl}
        Hold: LongInt;
       {$Else}
        Hold: ShortInt;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef AMD64}
        Asm
          Mov EAx, $F
          Mov RSi, Borrow
          Mov RBx, RAx
          And Al, Num1
          And Bl, Num2
          RCR byte [ RSi ], 1
          Mov Dx, 10
          SbB EAx, EBx
          SetL [ RSi ]
          JGE @Skip
          Add Ax, Dx
          @Skip:
          Div Dl
          Or Ah, $30
          Mov @Result, Ah
        End [ 'RAx', 'RBx', 'RDx', 'RSi' ];
       {$Else}
       {$IfDef Sibyl}
        Hold := Convert_To_Byte( Num1 );
        Hold := Hold - Convert_To_Byte( Num2 );
        Hold := Hold - Borrow;
       {$Else}
       {$IfDef Arm32}
        Asm
          LdR R0, Borrow
          LdRB R1, Num1
          LdRB R2, Num2
          LdRB R3, [ R0 ]
          And R1, R1, #0xF
          And R2, R2, #0xF
          And R3, R3, #1
          Sub R1, R1, R2
          Sub R1, R1, R3
          StRB R1, Hold
        End [ 'R0', 'R1', 'R2', 'R3' ];
       {$Else}
       {$IfDef Arm64}
        Asm
          LdR X0, Borrow
          LdRB W1, Num1
          LdRB W2, Num2
          LdRB W3, [ X0 ]
          And W1, W1, #0xF
          And W2, W2, #0xF
          And W3, W3, #1
          Sub W1, W1, W2
          Sub W1, W1, W3
          StRB W1, Hold
        End [ 'X0', 'W1', 'W2', 'W3' ];
       {$Else}
        Hold := Convert_To_Byte( Num1 ) - Convert_To_Byte( Num2 ) - Borrow;
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$EndIf} {Sibyl}
        If Hold < 0
          then
            Begin
              Borrow := 1;
              Inc( Hold, 10 );
            End
          else
            Borrow := 0;
        Subtract_Units := Convert_To_Char( Hold mod 10 );
       {$EndIf} {AMD64}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Multiply units.

    This function multiplies the given
    character by the given value and
    returns the result.

***************************************)

    Function Multiply_Units( Number: Char; Value: Byte; Var Add: Byte ): Char;
     {$IfDef AMD64}
      Assembler;
      Asm
        Mov Ax, $F
        Mov RDi, Add
        And Al, Number
        Mul byte ptr Value
        Add Al, [ RDi ]
        AdC Ah, 0
        Mov Bl, 10
        Div Bl
        Mov [ RDi ], Al
        Mov @Result, Ah
      End [ 'RBx', 'RDi' ];
     {$Else}
     {$IfDef Intel32}
     {$IfDef Delphi}
      Begin
        Asm
          Push EBx
          Push EDi
          Mov Ax, $F
          Mov EDi, Add
          And Al, Number
          Mul byte ptr Value
          Add Al, [ EDi ]
          AdC Ah, 0
          Mov EBx, 10
          Div Bl
          Mov [ EDi ], Al
          Mov Result, Ah
          Pop EDi
          Pop EBx
        End;
      End;
     {$Else}
      Assembler;
      Asm
        Push EBx
        Push EDi
        Mov Ax, $F
        Mov EDi, Add
        And Al, Number
        Mul byte ptr Value
        Add Al, [ EDi ]
        AdC Ah, 0
        Mov EBx, 10
        Div Bl
        Mov [ EDi ], Al
        MovZX EAx, Ah
        Pop EDi
        Pop EBx
      End;
     {$EndIf} {Delphi}
     {$Else}
     {$IfDef Intel16}
      Assembler;
      Asm
        LEs Di, Add
        Mov Al, Number
        And Al, $0F
        Mul Value
        Add Al, [ Es:Di ]
        AdC Ah, 0
        Mov Bx, 10
        Div Bl
        Mov [ Es:Di ], Al
        Mov Al, Ah
      End;
     {$Else}
      Const
        Title = 'Multiply_Units';
      Var
        Hold: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef Arm32}
        Hold := ( ( Byte( Number ) and $F ) * Value ) + Add;
        Add := Hold div 10;
        Multiply_Units := Chr( ( Hold - ( Add * 10 ) {mod 10} ) or $30 );
       {$Else}
       {$IfDef Arm64}
        Asm
         (* Hold := ( Convert_To_Byte( Number ) * Value ) + Add *)
          LdR X0, Add
          LdRB W1, Number
          LdRB W2, Value
          LdRB W3, [ X0 ]
          Mov W4, #10
          MAdd W1, W1, W2, W3
         (* Add := Hold div 10 *)
          UDiv W3, W1, W4
          StRB W3, [ X0 ]
         (* Multiply_Units := Chr( ( Hold - ( Add * 10 ) ) or $30 ) *)
          Mul W2, W3, W4
          Sub W0, W1, W2
          OrR W0, W0, #0x30
          StRB W0, __Result
        End [ 'X0', 'X1', 'X2', 'X3', 'X4' ];
       {$Else}
        Hold := ( Convert_To_Byte( Number ) * Value ) + Add;
        Add := Hold div 10;
        Multiply_Units := Convert_To_Char( Hold mod 10 );
       {$EndIf} {Arm64}
       {$EndIf} {Arm32}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;
     {$EndIf} {Intel16}
     {$EndIf} {Intel32}
     {$EndIf} {AMD64}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Single.

    This function returns a string
    corresponding to a number from zero
    to nineteen.

***************************************)

    Function Single( Number: ShortInt ): String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Single starting' );
       {$EndIf}
        Single := Singles[ Number ];
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Single finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Ten.

    This function returns a string
    corresponding to a number from zero
    to ninety nine.

***************************************)

    Function Ten( Number: ShortInt ): String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Ten starting' );
       {$EndIf}
        If Number > 19
          then
            Ten := Tens[ Number div 10 ] + Single( Number mod 10 )
          else
            Ten := Single( Number );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Ten finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Hundreds.

    This function returns a string
    corresponding to a number from zero
    to nine hundred and ninety nine.

***************************************)

    Function Hundreds( Number: Integer ): String;
      Var
        Small: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Hundreds starting' );
       {$EndIf}
        If Number < 100
          then
            Hundreds := Ten( Number )
          else
            Begin
              Small := Number mod 100;
              If Small = 0
                then
                  Hundreds := Singles[ Number div 100 ] + 'hundred '
                else
                  Hundreds := Singles[ Number div 100 ] + 'hundred and ' + Ten( Number mod 100 );
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Hundreds finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Thousands.

    This function returns a string
    corresponding to a number from zero
    to nine hundred and ninety nine
    thousand, nine hundred and ninety
    nine.

***************************************)

    Function Thousands( Number: LongInt ): String;
      Var
        Small,
        Large: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Thousands starting' );
       {$EndIf}
        If Number < 1000
          then
            Thousands := Hundreds( Number )
          else
            Begin
              Small := Number mod 1000;
              Large := Number div 100;
              If Small = 0
                then
                  Thousands := Hundreds( Number div 1000 ) + 'thousand '
                else
                  Case Large of
                    10:
                      Thousands := Hundreds( Number div 1000 ) + 'thousand and ' + Hundreds( Small );
                    11 .. 19:
                      Thousands := Hundreds( Number );
                    else
                      Thousands := Hundreds( Number div 1000 ) + 'thousand, ' + Hundreds( Small );
                  End; {Case}
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Thousands finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Millions.

    This function returns a string
    corresponding to a number from zero
    to nine hundred and ninety nine
    million, nine hundred and ninety
    nine thousand, nine hundred and
    ninety nine.

***************************************)

    Function Millions( Number: LongInt ): String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Millions starting' );
       {$EndIf}
        If Number < 1000000
          then
            Millions := Thousands( Number )
          else
            Millions := Hundreds( Number div 1000000 ) + 'million, ' + Thousands( Number mod 1000000 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Millions finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Write out number.

    As previously defined.

***************************************)

    Function Write_Out_Number( Number: LongInt ): String;
      Const
        Title = 'Write_Out_Number';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Write_out_number := Millions( Abs( Number ) );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get date.

    As previously defined.

***************************************)

    Procedure Get_Date( Var Data: String );
      Var
        Day,
        Year,
        Month,
       {$IfDef VirtualPascal}
        WeekDay: LongInt;
       {$Else}
        WeekDay: Word;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Date starting' );
       {$EndIf}
        GetDate( Year, Month, Day, WeekDay );
        Data := WeekDays[ WeekDay ] + Months[ Month ] + Days[ Day ] + Thousands( Year );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Date finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get time.

    As previously defined.

***************************************)

    Procedure Get_Time( Var Data: String );
      Var
        Hour,
        Minute,
        Second,
       {$IfDef VirtualPascal}
        Seconds: LongInt;
       {$Else}
        Seconds: Word;
       {$EndIf}
        Late: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Time starting' );
       {$EndIf}
        GetTime( Hour, Minute, Second, Seconds );
        Late := Hour >= 12;
        If Hour > 12
          then
            Dec( Hour, 12 );
        Data := Single( Hour ) + Ten( Minute );
        If Late
          then
            Data := Data + 'PM'
          else
            Data := Data + 'AM';
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Time finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get time 2.

    As previously defined.

***************************************)

    Procedure Get_Time2( Var Data: String );
      Var
        Hour,
        Minute,
        Second,
       {$IfDef VirtualPascal}
        Seconds: LongInt;
       {$Else}
        Seconds: Word;
       {$EndIf}
        Data1,
        Data2,
        Data3: String;
        Late: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Time2 starting' );
       {$EndIf}
        GetTime( Hour, Minute, Second, Seconds );
        Late := Hour >= 12;
        If Hour > 12
          then
            Dec( Hour, 12 );
        Str( Hour: 2, Data1 );
        Str( Minute: 2, Data2 );
        Str( Seconds: 2, Data3 );
        Data := Data1 + ':' + Data2 + ':' + Data3;
        If Late
          then
            Data := Data + ' PM'
          else
            Data := Data + ' AM';
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_Time2 finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove double blanks.

    As previously defined.

***************************************)

    Procedure Remove_Double_Blanks( Var Data: String );
      Const
        Title = 'Remove_Double_Blanks';
      Var
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Pos( '  ', Data );
        While Where <> 0 do
          Begin
            Delete( Data, Where, 1 );
            Where := Pos( '  ', Data );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Spread out string.

    As previously defined.

***************************************)

    Procedure Spread_Out_String( Var Data: String; Size: Byte );
      Const
        Title = 'Spread_Out_String';
      Var
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Remove_Double_Blanks( Data );
       { Convert spaces to zeros }
        For Indexer := 1 to Length( Data ) do
          If Data[ Indexer ] = ' '
            then
              Data[ Indexer ] := #0;
       { Spread out the string }
        If Pos( #0, Data ) <> 0
          then
            While Length( Data ) < Size do
              Begin
                Indexer := 1;
                While ( Indexer < Length( Data ) ) and ( Length( Data ) < Size ) do
                  Begin
                    If Data[ Indexer ] = #0
                      then
                        Insert( ' ', Data, Succ( Indexer ) );
                    Inc( Indexer );
                  End;
              End;
       { Convert zeros back to spaces }
        For Indexer := 1 to Length( Data ) do
          If Data[ Indexer ] = #0
            then
              Data[ Indexer ] := ' ';
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove all blanks.

    As previously defined.

***************************************)

    Procedure Remove_All_Blanks( Var Data: String );
      Const
        Title = 'Remove_All_Blanks';
      Var
        Indexer: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
{$IfDef Old}
        For Indexer := Length( Data ) downto 1 do
          If Data[ Indexer ] = ' '
            then
              Delete( Data, Indexer, 1 );
{$Else}
        Indexer := Pos( ' ', Data );
        While Indexer <> 0 do
          Begin
            Delete( Data, Indexer, 1 );
            Indexer := Pos( ' ', Data );
          End;
{$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Comma the string.

    As previously defined.

***************************************)

    Procedure Comma_The_String( Var Data: String );
      Const
        Title = 'Comma_The_String';
      Var
        Where: Word;
        The_Length: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Pos( Decimal_Separator, Data );
        If Where = 0
          then
            The_Length := Length( Data )
          else
            The_Length := Pred( Where );
        While ( The_Length > 0 ) and ( not ( Data[ The_Length ] in Number_Set ) ) do
          Dec( The_Length );
        While ( ( The_Length - 3 ) > 0 ) and ( Data[ The_Length - 3 ] in Number_Set ) do
          Begin
            Insert( Thousands_Separator, Data, ( The_Length - 2 ) );
            Dec( The_Length, 3 );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Capitalize.

    As previously defined.

***************************************)

    Procedure Capitalize( Var Data: String );
      Const
        Title = 'Capitalize';
      Var
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        For Indexer := 1 to Length( Data ) do
         {$IfDef Old}
          If Data[ Indexer ] in [ 'a' .. 'z' ]
            then
              Data[ Indexer ] := Chr( Ord( Data[ Indexer ] ) + ( Ord( 'A' ) - Ord( 'a' ) ) );
          {$Else}
           Data[ Indexer ] := UpCase( Data[ Indexer ] );
          {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Clean string.

    This function cleans the numerical
    string of any foreign characters.
    It returns the sign  of the string
    separately.  Useful for clearing
    away commas and other characters.

***************************************)

    Function Clean_String( Var Number: String ): Sign;
      Const
        Title = 'Clean_String';
      Var
        Signs,
        Indexer: Word;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Signs := 0;
        Indexer := 1;
        While Indexer <= Length( Number ) do
          Begin
            If Number[ Indexer ] = '-'
              then
                Inc( Signs );
            If not ( Number[ Indexer ] in Number_Set )
              then
                Delete( Number, Indexer, 1 )
              else
                Inc( Indexer );
          End;
        If Odd( Signs )
          then
            Clean_String := Negative
          else
            Clean_String := Positive;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Extend string.

    This procedure takes two integer
    strings and extends one of them
    until they are both of equal size.

***************************************)

    Procedure Extend_String( Var Number1, Number2: String );
      Const
        Title = 'Extend_String';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While Length( Number1 ) < Length( Number2 ) do
          Number1 := '0' + Number1;
        While Length( Number1 ) > Length( Number2 ) do
          Number2 := '0' + Number2;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove front zeros.

    This procedure removes the front
    zeros of the given string.

***************************************)

    Procedure Remove_Front_Zeros( Var Number: String );
      Const
        Title = 'Remove_Front_Zeros';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        While ( Length( Number ) > 0 ) and ( Number[ 1 ] = '0' ) do
          Delete( Number, 1, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Clear string.

    This function takes a numerical
    string and clears away all un-
    necessary characters.  It returns
    the string's sign separately.  This
    function makes the string a real
    number.

***************************************)

    Function Clear_String( Var Number: String ): Sign;
      Const
        Title = 'Clear_String';
      Var
        Signs,
        Indexer: Byte;
        Points: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Signs := 0;
        Points := False;
        Indexer := 1;
        While Indexer <= Length( Number ) do
          Begin
            If Number[ Indexer ] = '-'
              then
                Inc( Signs );
            If not ( Number[ Indexer ] in [ '0' .. '9', Decimal_Separator ] )
              then
                Delete( Number, Indexer, 1 )
              else
                If Number[ Indexer ] = Decimal_Separator
                  then
                    If Points
                      then
                        Delete( Number, Indexer, 1 )
                      else
                        Begin
                          Points := True;
                          Inc( Indexer );
                        End
                  else
                    Inc( Indexer );
          End;
        If Odd( Signs )
          then
            Clear_String := Negative
          else
            Clear_String := Positive;
        If not Points
          then
            Number := Number + Decimal_Separator;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Position point.

    This function returns the position
    of the decimal point or the country
    delimitor as a value from the end of
    the string.

***************************************)

    Function Position_Point( Data: String ): Byte;
     {$IfDef FreePascal} Inline; {$EndIf}
      Const
        Title = 'Position_Point';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Position_Point := Length( Data ) - Pos( Decimal_Separator, Data );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Expand strings.

    This procedure takes two real
    numerical strings and expands the
    smaller until it is the same size as
    the large.

***************************************)

    Procedure Expand_Strings( Var Number1, Number2: String );
      Const
        Title = 'Expand_Strings';
      Var
        Position1,
        Position2: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Position1 := Pos( Decimal_Separator, Number1 );
        Position2 := Pos( Decimal_Separator, Number2 );
        While Position1 < Position2 do
          Begin
            Inc( Position1 );
            Number1 := '0' + Number1;
          End;
        While Position1 > Position2 do
          Begin
            Inc( Position2 );
            Number2 := '0' + Number2;
          End;
        Position1 := Length( Number1 );
        Position2 := Length( Number2 );
        While Position1 < Position2 do
          Begin
            Inc( Position1 );
            Number1 := Number1 + '0';
          End;
        While Position1 > Position2 do
          Begin
            Inc( Position2 );
            Number2 := Number2 + '0';
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Equalize strings.

    This function takes two numerical
    real strings and makes them equal so
    that they can be operated upon
    evenly.

***************************************)

    Function Equalize_Strings( Var Number1, Number2: String; Var Sign1, Sign2: Sign ): Byte;
      Const
        Title = 'Equalize_Strings';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Sign1 := Clear_String( Number1 );
        Sign2 := Clear_String( Number2 );
        Expand_Strings( Number1, Number2 );
        Equalize_Strings := Position_Point( Number1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Remove point.

    This function removes the decimal
    separator from the numerical real
    strings.  It returns zero if
    successful, otherwise an error code.

***************************************)

    Function Remove_Point( Var Number: String ): Integer;
      Const
        Title = 'Remove_Point';
      Var
        Position: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Position := Pos( Decimal_Separator, Number );
        If Position = 0
          then
            Remove_Point := Invalid_Floating_Point_Operation
          else
            Begin
              Delete( Number, Position, 1 );
              Remove_Point := 0;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Insert point.

    This procedure inserts a decimal
    separator character into the string
    at the given location from the end.

***************************************)

    Procedure Insert_Point( Var Number: String; Position: Byte );
      Const
        Title = 'Insert_Point';
      Var
        Where: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Where := Succ( Length( Number ) - Position );
        Insert( Decimal_Separator, Number, Where );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal add.

    This procedure adds two string
    numbers together and returns the
    result in My_Result.

***************************************)

    Procedure Internal_Add( Var Number1, Number2, My_Result: String );
      Const
        Title = 'Internal_Add';
      Var
        Carry,
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Carry := 0;
       {$IfDef Quick}
        My_Result[ 0 ] := Number1[ 0 ];
       {$Else}
        My_Result := Number1;
       {$EndIf}
        For Indexer := Length( Number1 ) downto 1 do
          My_Result[ Indexer ] := Add_Units( Number1[ Indexer ], Number2[ Indexer ], Carry );
        If Carry = 1
          then
            My_Result := '1' + My_Result;
        Remove_Front_Zeros( My_Result );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  function:  Internal subtract.

    This function subtracts the second
    numerical string from the first and
    returns the result.  It returns
    zero if successful, otherwise an
    error code.

***************************************)

    Function Internal_Subtract( Var Number1, Number2, My_Result: String ): Integer;
      Const
        Title = 'Internal_Subtract';
      Var
        Borrow,
        Indexer: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Internal_Subtract := 0;
        Borrow := 0;
       {$IfDef Quick}
        My_Result[ 0 ] := Number1[ 0 ];
       {$Else}
        My_Result := Number1;
       {$EndIf}
        For Indexer := Length( Number1 ) downto 1 do
          My_Result[ Indexer ] := Subtract_Units( Number1[ Indexer ], Number2[ Indexer ], Borrow );
        If Borrow = 1
          then
            Internal_Subtract := Floating_Point_Overflow
          else
            Remove_Front_Zeros( My_Result );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Internal multiply.

    This procedure multiplies the
    numerical string by the given value.

***************************************)

    Procedure Internal_Multiply( Var Number: String; Value: Byte );
      Const
        Title = 'Internal_Multiply';
      Var
        My_Result: String;
        Indexer: Word_Type;
        Add: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        If Value <> 1
          then
            If Value = 0
              then
                Begin
                  For Indexer := Length( Number ) downto 1 do
                    Number[ Indexer ] := '0';
                End
              else
                Begin
                  Add := 0;
                 {$IfDef Quick}
                  My_Result[ 0 ] := Succ( Number[ 0 ] );
                  For Indexer := Length( Number ) downto 1 do
                    My_Result[ Succ( Indexer ) ] := Multiply_Units( Number[ Indexer ], Value, Add );
                  My_Result[ 1 ] := Convert_To_Char( Add );
                 {$Else}
                  My_Result := Number;
                  For Indexer := Length( Number ) downto 1 do
                    My_Result[ Indexer ] := Multiply_Units( Number[ Indexer ], Value, Add );
                  My_Result := Convert_To_Char( Add ) + My_Result;
                 {$EndIf}
                  Number := My_Result;
                End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add easy.

    This function returns the result of
    adding the two given numbers.

***************************************)

    Function Add_Easy( Number1, Number2: String ): String;
      Var
        My_Result: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Easy starting' );
       {$EndIf}
        Extend_String( Number1, Number2 );
        Internal_Add( Number1, Number2, My_Result );
       { Set the result }
        Add_Easy := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Add_Easy finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Subtract easy.

    This function returns the result of
    subtracting the second given number
    from the first.  It returns an empty
    string on an error.

***************************************)

    Function Subtract_Easy( Number1, Number2: String ): String;
      Var
        My_Error_Code: Integer;
        My_Result: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Subtract_Easy starting' );
       {$EndIf}
        My_Result := '';
        Extend_String( Number1, Number2 );
        Subtract_Easy := My_Result;
        My_Error_Code := Internal_Subtract( Number1, Number2, My_Result );
        If My_Error_Code = 0
          then
            Subtract_Easy := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Subtract_Easy finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add clean string.

    This function adds two strings
    together, or subtracts one from the
    other, depending on the signs.  It
    returns an empty string for errors.

***************************************)

    Function Add_Clean_String( Number1, Number2: String; Sign1, Sign2: Sign ): String;
      Const
        Title = 'Add_Clean_String';
      Var
        My_Error_Code: Integer;
        My_Result: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Extend_String( Number1, Number2 );
        If Sign1 = Sign2
          then
            Begin
              Internal_Add( Number1, Number2, My_Result );
              If Sign1 = Negative
                then
                  My_Result := '-' + My_Result;
            End
          else
            If Number1 > Number2
              then
                Begin
                  My_Error_Code := Internal_Subtract( Number1, Number2, My_Result );
                  If My_Error_Code <> 0
                    then
                      My_Result := ''
                    else
                      If Sign1 = Negative
                        then
                          My_Result := '-' + My_Result;
                End
              else
                Begin
                  My_Error_Code := Internal_Subtract( Number2, Number1, My_Result );
                  If My_Error_Code <> 0
                    then
                      My_Result := ''
                    else
                      If Sign2 = Negative
                        then
                          My_Result := '-' + My_Result;
                End;
       { Set the return value }
        Add_Clean_String := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Multiply clean string.

    This function multiplies the two
    given strings together, then adjusts
    their signs and returns the results
    in a string.

***************************************)

    Function Multiply_Clean_String( Number1, Number2: String; Sign1, Sign2: Sign ): String;
      Const
        Title = 'Multiply_Clean_String';
      Var
        Temp,
        Total,
        Zeros: String;
        Indexer: Word_Type;
        Value: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Total := '0';
        Zeros := '';
        For Indexer := Length( Number2 ) downto 1 do
          Begin
            Value := Convert_To_Byte( Number2[ Indexer ] );
            If Value <> 0
              then
                Begin
                  Temp := Number1;
                  Internal_Multiply( Temp, Value );
                  Temp := Temp + Zeros;
                  Total := Add_Easy( Temp, Total );
                End;
            Zeros := Zeros + '0';
          End;
        If Sign1 <> Sign2
          then
            Total := '-' + Total;
       { Set the return value }
        Multiply_Clean_String := Total;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Divide internal.

    This procedure divides the Remainder
    by the Value using the classic shift
    and subtract strategy and returns
    the result.

***************************************)

    Procedure Divide_Internal( Value: String; Var Remainder, My_Result: String );
      Const
        Title = 'Divide_Internal';
      Var
        Counter: Integer;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Extend_String( Remainder, Value );
        Counter := 0;
        While Remainder > Value do
          Begin
            Value := Value + '0';
            Remove_Front_Zeros( Remainder );
            Remove_Front_Zeros( Value );
            Extend_String( Remainder, Value );
            Inc( Counter );
          End;
        If Counter > 0
          then
            Delete( Value, Length( Value ), 1 );
        Repeat
          Extend_String( Remainder, Value );
          If Remainder > Value
            then
              Repeat
                Inc( My_Result[ Length( My_Result ) ] );
                Remainder := Subtract_Easy( Remainder, Value );
                If Remainder <> ''
                  then
                    Extend_String( Remainder, Value );
              Until ( Remainder < Value ) or ( Remainder = '' );
          While ( Remainder < Value ) and ( Counter > 0 ) do
            Begin
              My_Result := My_Result + '0';
              Dec( Counter );
              Delete( Value, Length( Value ), 1 );
              Extend_String( Remainder, Value );
            End;
        Until Counter < 1;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Divide clean strings.

    This procedure divides the second
    number into the first then adjusts
    the signs.

***************************************)

    Procedure Divide_Clean_String( Number1, Number2: String; Sign1, Sign2: Sign; Var My_Result, Remainder: String );
      Const
        Title = 'Divide_Clean_String';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := '0';
        Remainder := Number1;
        Extend_String( Number1, Number2 );
        If Number1 >= Number2
          then
            Divide_Internal( Number2, Remainder, My_Result );
        If Length( My_Result ) > 1
          then
           {$IfDef Quick}
            Dec( My_Result[ 0 ] );
           {$Else}
            Delete( My_Result, Length( My_Result ), 1 );
           {$EndIf} {Quick}
        Remove_Front_Zeros( Remainder );
        If Sign1 <> Sign2
          then
            Begin
              My_Result := '-' + My_Result;
              Remainder := '-' + Remainder;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Div clean strings.

    This procedure div the second number
    into the first then adjusts the
    signs.  The division is performed
    using the classic shift and subtract
    strategy.

***************************************)

    Procedure Div_Clean_String( Number1, Number2: String; Sign1, Sign2: Sign; Var My_Result, Remainder: String );
      Const
        Title = 'Div_Clean_String';
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := '0';
        Remainder := Number1;
        Extend_String( Number1, Number2 );
        If Number1 >= Number2
          then
            Divide_Internal( Number2, Remainder, My_Result );
        If Length( My_Result ) > 1
          then
           {$IfDef Quick}
            Dec( My_Result[ 0 ] );
           {$Else}
            Delete( My_Result, Length( My_Result ), 1 );
           {$EndIf}
        Remove_Front_Zeros( Remainder );
        If Remainder <> ''
          then
            Begin
              My_Result := My_Result + Decimal_Separator;
              While ( Remainder <> '' ) and ( Length( My_Result ) < 254 ) do
                Begin
                  Repeat
                    Remove_Front_Zeros( Remainder );
                    Remove_Front_Zeros( Number2 );
                    My_Result := My_Result + '0';
                    Remainder := Remainder + '0';
                    Extend_String( Remainder, Number2 );
                  Until Remainder > Number2;
                  Repeat
                    Remove_Front_Zeros( Remainder );
                    Remove_Front_Zeros( Number2 );
                    Inc( Byte( My_Result[ Length( My_Result ) ] ) );
                    Remainder := Subtract_Integer_String( Remainder, Number2 );
                    Extend_String( Remainder, Number2 );
                  Until Remainder < Number2;
                End;
            End;
        If Sign1 <> Sign2
          then
            Begin
              My_Result := '-' + My_Result;
              Remainder := '-' + Remainder;
            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add integer string.

    As previously defined.

***************************************)

    Function Add_Integer_String( Number1, Number2: String ): String;
      Const
        Title = 'Add_Integer_String';
      Var
        Sign1,
        Sign2: Sign;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Sign1 := Clean_String( Number1 );
        Sign2 := Clean_String( Number2 );
        Add_Integer_String := Add_Clean_String( Number1, Number2, Sign1, Sign2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Subtract integer string.

    As previously defined.

***************************************)

    Function Subtract_Integer_String( Number1, Number2: String ): String;
      Const
        Title = 'Subtract_Integer_String';
      Var
        Sign1,
        Sign2: Sign;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Sign1 := Clean_String( Number1 );
        Sign2 := Clean_String( Number2 );
        Case Sign2 of
          Positive:
            Sign2 := Negative;
          Negative:
            Sign2 := Positive;
        End; {Case}
        Subtract_Integer_String := Add_Clean_String( Number1, Number2, Sign1, Sign2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Multiply integer string.

    As previously defined.

***************************************)

    Function Multiply_Integer_String( Number1, Number2: String ): String;
      Const
        Title = 'Multiply_Integer_String';
      Var
        Sign1,
        Sign2: Sign;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Sign1 := Clean_String( Number1 );
        Sign2 := Clean_String( Number2 );
        Multiply_Integer_String := Multiply_Clean_String( Number1, Number2, Sign1, Sign2 );
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Divide integer string.

    As previously defined.

***************************************)

    Function Divide_Integer_String( Number1, Number2: String ): String;
      Const
        Title = 'Divide_Integer_String';
      Var
        My_Result,
        Remainder: String;
        Sign1,
        Sign2: Sign;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Sign1 := Clean_String( Number1 );
        Sign2 := Clean_String( Number2 );
        Divide_Clean_String( Number1, Number2, Sign1, Sign2, My_Result, Remainder );
        Divide_Integer_String := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Mod integer string.

    As previously defined.

***************************************)

    Function Mod_Integer_String( Number1, Number2: String ): String;
      Const
        Title = 'Mod_Integer_String';
      Var
        My_Result,
        Remainder: String;
        Sign1,
        Sign2: Sign;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Sign1 := Clean_String( Number1 );
        Sign2 := Clean_String( Number2 );
        Divide_Clean_String( Number1, Number2, Sign1, Sign2, My_Result, Remainder );
        Mod_Integer_String := Remainder;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Add real string.

    As previously defined.

***************************************)

    Function Add_Real_String( Number1, Number2: String ): String;
      Const
        Title = 'Add_Real_String';
      Var
        My_Error_Code: Integer;
        My_Result: String;
        Sign1,
        Sign2: Sign;
        Position: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := '';
        Position := Equalize_Strings( Number1, Number2, Sign1, Sign2 );
        My_Error_Code := Remove_Point( Number1 );
        If My_Error_Code = 0
          then
            My_Error_Code := Remove_Point( Number2 );
        If My_Error_Code = 0
          then
            Begin
              My_Result := Add_Clean_String( Number1, Number2, Sign1, Sign2 );
              If My_Result <> ''
                then
                  Insert_Point( My_Result, Position );
            End;
        Add_Real_String := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Subtract real string.

    As previously defined.

***************************************)

    Function Subtract_Real_String( Number1, Number2: String ): String;
      Const
        Title = 'Subtract_Real_String';
      Var
        My_Error_Code: Integer;
        My_Result: String;
        Sign1,
        Sign2: Sign;
        Position: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := '';
        Position := Equalize_Strings( Number1, Number2, Sign1, Sign2 );
        Case Sign2 of
          Positive:
            Sign2 := Negative;
          Negative:
            Sign2 := Positive;
        End; {Case}
        My_Error_Code := Remove_Point( Number1 );
        If My_Error_Code = 0
          then
            My_Error_Code := Remove_Point( Number2 );
        If My_Error_Code = 0
          then
            Begin
              My_Result := Add_Clean_String( Number1, Number2, Sign1, Sign2 );
              If My_Result <> ''
                then
                  Insert_Point( My_Result, Position );
            End;
        Subtract_Real_String := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Multiply real string.

    As previously defined.

***************************************)

    Function Multiply_Real_String( Number1, Number2: String ): String;
      Const
        Title = 'Multiply_Real_String';
      Var
        My_Error_Code: Integer;
        My_Result: String;
        Sign1,
        Sign2: Sign;
        Position1,
        Position2: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := '';
        Sign1 := Clear_String( Number1 );
        Sign2 := Clear_String( Number2 );
        Position1 := Position_Point( Number1 );
        Position2 := Position_Point( Number2 );
        My_Error_Code := Remove_Point( Number1 );
        If My_Error_Code = 0
          then
            My_Error_Code := Remove_Point( Number2 );
        If My_Error_Code = 0
          then
            Begin
              My_Result := Multiply_Clean_String( Number1, Number2, Sign1, Sign2 );
              Insert_Point( My_Result, ( Position1 + Position2 ) );
            End;
        Multiply_Real_String := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Divide real string.

    As previously defined.

***************************************)

    Function Divide_Real_String( Number1, Number2: String ): String;
      Const
        Title = 'Divide_Real_String';
      Var
        My_Error_Code: Integer;
        My_Result,
        Remainder: String;
        Sign1,
        Sign2: Sign;
        Position: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        My_Result := '';
        Position := Equalize_Strings( Number1, Number2, Sign1, Sign2 );
        My_Error_Code := Remove_Point( Number1 );
        If My_Error_Code = 0
          then
            My_Error_Code := Remove_Point( Number2 );
        If My_Error_Code = 0
          then
            Div_Clean_String( Number1, Number2, Sign1, Sign2, My_Result, Remainder );
        Divide_Real_String := My_Result;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Expand.

    As previously defined.

***************************************)

    Function Expand( Data: Char; Width: Byte ): String;
      Var
        Temporary_Data: String;
       {$IfNDef Quick}
        Counter: Byte;
       {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Expand starting' );
       {$EndIf}
       {$IfDef Quick}
        Temporary_Data[ 0 ] := Char( Width );
        FillChar( Temporary_Data[ 1 ], Width, Data );
       {$Else}
        Temporary_Data := '';
        For Counter := 1 to Width do
          Temporary_Data := Temporary_Data + Data;
       {$EndIf} {Quick}
        Expand := Temporary_Data;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Expand finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Center.

    As previously defined.

***************************************)

    Function Center( Data: String; Width: Byte; Fill: Char ): String;
      Var
        Front: Boolean;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Center starting' );
       {$EndIf}
        Front := True;
        While Length( Data ) < Width do
          Begin
            If Front
              then
                Data := Fill + Data
              else
                Data := Data + Fill;
            Front := not Front;
          End;
        Center := Data;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Center finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Push to.

    As previously defined.

***************************************)

    Function Push_To( Front, Back: String; Limit: Byte; Fill: Char ): String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Push_To starting' );
       {$EndIf}
        While ( Length( Front ) + Length( Back ) ) < Limit do
          Front := Front + Fill;
        Push_To := Front;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Push_To finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Poll country info.

    This procedure gets country specific
    information from the operating
    system so that the code can convert
    from one country format to another.

***************************************)

    Procedure Poll_Country_Info( Var Data: Country_Info );
      Const
        Title = 'Poll_Country_Info';
     {$IfDef MSDOS}
      Var
        The_Registers: Registers;
     {$EndIf}
     {$IfDef OS2}
      Var
        My_Result: LongInt;
        Actual_Length,
        Reporting_Length: LongWord;
        Country_Code: CountryCode;
        Country_Information: CountryInfo;
     {$EndIf}
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       {$IfDef MSDOS}
        The_Registers.Ds := Seg( Data );
        The_Registers.Dx := Ofs( Data );
        The_Registers.Ah := $38;
        The_Registers.Al := 0;
        The_Registers.Bx := 0;
        MSDOS( The_Registers );
        If ( The_Registers.Bx = 0 )
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, Title + ': System error!' );
             {$EndIf}
              WriteLn( Title + ': System error.' );
              Halt;
            End;
       {$Else}
       {$IfDef OS2}
        Reporting_Length := SizeOf( CountryInfo );
        Country_Code.Country := 0;
        Country_Code.CodePage := 0;
        My_Result := DOSQueryCtryInfo( Reporting_Length, Country_Code, Country_Information, Actual_Length );
        If My_Result <> 0
          then
            Begin
             {$IfDef Trace}
              TWriteLnInt( Trace_File, Title + ': System error: ', My_Result );
             {$EndIf}
              RunError( My_Result );
            End
          else
            Begin
              Data.Date_Format := Country_Information.fsDateFmt;
              Data.Currency_Symbol_2 := Z_String_5( Country_Information.SzCurrency );
              Data.Thousands_Separator_2 := Z_String_2( Country_Information.szThousandsSeparator );
              Data.Decimal_Separator_2 := Z_String_2( Country_Information.szDecimal );
              Data.Date_Separator := Z_String_2( Country_Information.szDateSeparator );
              Data.Time_Separator := Z_String_2( Country_Information.szTimeSeparator );
              Data.Currency_Symbol_Location := Country_Information.fsCurrencyFmt;
              Data.Currency_Decimal_Places := Country_Information.cDecimalPlace;
              Data.Time_format := Country_Information.fsTimeFmt;
              Data.List_Separator := Z_String_2( Country_Information.szDataSeparator );
            End;
       {$Else}
       {$IfDef WindowsAll}
       {$IfDef noVirtualPascal} { Should be defined but isn't, What gives? }
        Data.Date_Format := 0;
        Data.Currency_Symbol_2 := '$'+#0+#0+#0+#0;
        Data.Thousands_Separator_2[ 1 ] := ThousandSeparator;
        Data.Thousands_Separator_2[ 2 ] := #0;
        Data.Decimal_Separator_2[ 1 ] := DecimalSeparator;
        Data.Decimal_Separator_2[ 2 ] := #0;
        Data.Date_Separator[ 1 ] := DateSeparator;
        Data.Date_Separator[ 2 ] := #0;
        Data.Time_Separator[ 1 ] := TimeSeparator;
        Data.Time_Separator[ 2 ] := #0;
        Data.Currency_Symbol_Location := CurrencyFormat;
        Data.Currency_Decimal_Places := CurrencyDecimals;
        Data.Time_format := 0;
        Data.List_Separator := ','+#0;
       {$Else}
       {$IfDef FreePascal}
        Data.Date_Format := 0;
        Data.Currency_Symbol_2 := '$'+#0+#0+#0+#0;
        Data.Thousands_Separator_2[ 1 ] := ThousandSeparator;
        Data.Thousands_Separator_2[ 2 ] := #0;
        Data.Decimal_Separator_2[ 1 ] := DecimalSeparator;
        Data.Decimal_Separator_2[ 2 ] := #0;
        Data.Date_Separator[ 1 ] := DateSeparator;
        Data.Date_Separator[ 2 ] := #0;
        Data.Time_Separator[ 1 ] := TimeSeparator;
        Data.Time_Separator[ 2 ] := #0;
        Data.Currency_Symbol_Location := CurrencyFormat;
        Data.Currency_Decimal_Places := CurrencyDecimals;
        Data.Time_format := 0;
        Data.List_Separator[ 1 ] := ListSeparator;
        Data.List_Separator[ 2 ] := #0;
       {$Else}
        Data.Date_Format := 0;
        Data.Currency_Symbol_2 := '$'+#0+#0+#0+#0;
        Data.Thousands_Separator_2 := ','+#0;
        Data.Decimal_Separator_2 := '.'+#0;
        Data.Date_Separator := '/'+#0;
        Data.Time_Separator := ':'+#0;
        Data.Currency_Symbol_Location := 0;
        Data.Currency_Decimal_Places := 2;
        Data.Time_format := 0;
        Data.List_Separator := ','+#0;
       {$EndIf} {FP}
       {$EndIf} {VP}
       {$Else}
       { This is a temporary solution }
        Data.Date_Format := 0;
        Data.Currency_Symbol_2 := '$'+#0+#0+#0+#0;
        Data.Thousands_Separator_2 := ','+#0;
        Data.Decimal_Separator_2 := '.'+#0;
        Data.Date_Separator := '/'+#0;
        Data.Time_Separator := ':'+#0;
        Data.Currency_Symbol_Location := 0;
        Data.Currency_Decimal_Places := 2;
        Data.Time_format := 0;
        Data.List_Separator := ','+#0;
       {$EndIf} {Win}
       {$EndIf} {OS/2}
       {$EndIf} {MSDOS}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Get country info.

    This procedure sets the global
    variables so that they reflect the
    particular format of the country
    they are to be used in.

***************************************)

    Procedure Get_Country_Info;
      Const
        Title = 'Get_Country_Info';
       {$IfDef MSDOS}
       {$IfDef Ver40}
        DOSVersion: LongInt = 1;
       {$EndIf} {Ver40}
       {$EndIf} {MSDOS}
      Var
        Data: Country_Info;
        Indexer: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
        Poll_Country_Info( Data );
       {$IfDef OS2}
        Decimal_Separator := Data.Decimal_Separator_2[ 1 ];
        Thousands_Separator := Data.Thousands_Separator_2[ 1 ];
        Currency_Symbol := '';
        For Indexer := 1 to 4 do
          If Data.Currency_Symbol_2[ Indexer ] <> #0
            then
              Currency_Symbol := Currency_Symbol + Data.Currency_Symbol_2[ Indexer ];
        Date_Separator := Data.Date_Separator[ 1 ];
        Time_Separator := Data.Time_Separator[ 1 ];
        Case Data.Date_Format of
          0:
            Date_Format := American;
          1:
            Date_Format := European;
          2:
            Date_Format := Japanese;
          else
            Date_Format := American;
        End;  {Case}
        Case Data.Currency_Symbol_Location of
          0:
            Currency_Location := Before;
          1:
            Currency_Location := After;
          2:
            Currency_Location := Spaced_Before;
          3:
            Currency_Location := Spaced_After;
          4:
            Decimal_Separator := Currency_Symbol[ 1 ];
          else
            Currency_Location := Before;
        End; {Case}
        Currency_Decimal_Places := Data.Currency_Decimal_Places;
        Case Data.Time_Format of
          0:
            Time_Format := Hour_12;
          1:
            Time_Format := Hour_24;
          else
            Time_Format := Hour_24;
        End; {Case}
        List_Separator := Data.List_Separator[ 1 ];
       {$Else}
        If ( Lo( DOSVersion ) = 2 ) or American_Only
          then
            Begin
              If American_Only
                then
                  Begin
                    Decimal_Separator := '.';
                    Currency_Symbol := '$';
                    Thousands_Separator := ',';
                  End
                else
                  Begin
                    Decimal_Separator := Data.Decimal_Separator_1[ 1 ];
                    Currency_Symbol := Data.Currency_Symbol_1[ 1 ];
                    Thousands_Separator := Data.Thousands_Separator_1[ 1 ];
                  End;
              Date_Format := American;
              Date_Separator := '/';
              Time_Separator := ':';
              Currency_Location := Before;
              Currency_Decimal_Places := 2;
              Time_Format := Hour_12;
              List_Separator := ',';
            End
          else
            Begin
              Decimal_Separator := Data.Decimal_Separator_2[ 1 ];
              Thousands_Separator := Data.Thousands_Separator_2[ 1 ];
              Currency_Symbol := '';
              For Indexer := 1 to 4 do
                If Data.Currency_Symbol_2[ Indexer ] <> #0
                  then
                    Currency_Symbol := Currency_Symbol + Data.Currency_Symbol_2[ Indexer ];
              Date_Separator := Data.Date_Separator[ 1 ];
              Time_Separator := Data.Time_Separator[ 1 ];
              Case Data.Date_Format of
                0:
                  Date_Format := American;
                1:
                  Date_Format := European;
                2:
                  Date_Format := Japanese;
                else
                  Date_Format := American;
              End; {Case}
              Case Data.Currency_Symbol_Location of
                0:
                  Currency_Location := Before;
                1:
                  Currency_Location := After;
                2:
                  Currency_Location := Spaced_Before;
                3:
                  Currency_Location := Spaced_After;
                4:
                  Decimal_Separator := Currency_Symbol[ 1 ];
                else
                  Currency_Location := Before;
              End; {Case}
              Currency_Decimal_Places := Data.Currency_Decimal_Places;
              Case Data.Time_Format of
                0:
                  Time_Format := Hour_12;
                1:
                  Time_Format := Hour_24;
                else
                  Time_Format := Hour_24;
              End; {Case}
              List_Separator := Data.List_Separator[ 1 ];
            End;
       {$EndIf} {OS/2}
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  To String.

    As previously defined.

***************************************)

   {$IfNDef SpeedPascal}
    Function ToStr( Value: LongInt ): String;
      Var
        Hold: String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ToStr starting' );
       {$EndIf}
        Str( Value, Hold );
        ToStr := Hold;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ToStr finished' );
       {$EndIf}
      End;
   {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  To Hexadecimal String.

    As previously defined.

***************************************)

    Function ToHexStr( Value: LongInt ): String;
      Const
        HexArray: Array[ 0 .. 15 ] of Char = '0123456789ABCDEF';
      Var
        Hold: String;
        Counter: Word_Type;
        Nibble: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ToHexStr starting' );
       {$EndIf}
        Hold := '';
        For Counter := 1 to 8 do
          Begin
            Nibble := Value and $F;
            Value := Value shr 4;
            Hold := HexArray[ Nibble ] + Hold;
            If Value = 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'ToHexStr exiting' );
                 {$EndIf}
                  ToHexStr := Hold;
                  Exit;
                End;
          End;
        ToHexStr := Hold;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ToHexStr finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  To Binary String.

    As previously defined.

***************************************)

    Function ToBinStr( Value: LongInt ): String;
      Const
        BitArray: Array[ 0 .. 1 ] of Char = ( '0', '1' );
      Var
        Hold: String;
        Counter: Word_Type;
        Bit: Byte;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ToBinStr starting' );
       {$EndIf}
        Hold := '';
        For Counter := 1 to 32 do
          Begin
            Bit := Value and $1;
            Value := LongInt( Value shr 1 );
            Hold := BitArray[ Bit ] + Hold;
            If Value = 0
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, 'ToBinStr exiting' );
                 {$EndIf}
                  ToBinStr := Hold;
                  Exit;
                End;
          End;
        ToBinStr := Hold;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'ToBinStr finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove Front Spaces.

    As previously defined.

***************************************)

    Procedure Remove_Front_Spaces( Var Data: String );
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remove_Front_Spaces starting' );
       {$EndIf}
        While ( Length( Data ) > 0 ) and ( Data[ 1 ] = ' ' ) do
          Delete( Data, 1, 1 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remove_Front_Spaces finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Remove trailing Spaces.

    This procedure removes the trailing
    spaces from the string.

***************************************)

    Procedure Remove_Trailing_Spaces( Var Data: String );
      Var
        String_Length: Word_Type;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remove_Trailing_Spaces starting with ' + Data );
       {$EndIf}
        String_Length := Length( Data );
        While ( String_Length > 0 ) and ( Data[ String_Length ] = ' ' ) do
          Begin
            Data := Copy( Data, 1, Pred( String_Length ) );
            Dec( String_Length );
          End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Remove_Trailing_Spaces finished with ' + Data );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Hex value.

    As previously defined.

***************************************)

    Function Hex_Value( Data: String; Var Value: Integer ): Word;
      Const
        Title = 'Hex_Value';
      Var
        Code,
        My_Index: Word;
        My_Value: Byte;
        Character: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Remove all blanks from the string }
        Remove_All_Blanks( Data );
       { Set up initial value }
        Value := 0;
        My_Value := 0;
       { For each value in the string do... }
        For My_Index := 1 to Length( Data ) do
          Begin
           { Set return code to current index }
            Code := My_Index;
            Character := Data[ Code ];
           { If the value is a number then do conversion }
            Case Character of
              '0' .. '9':
                My_Value := Look_Up_Number[ Character ];
              'A' .. 'F':
                My_Value := Look_Up_Letter[ Character ];
              'a' .. 'f':
                My_Value := Look_Up_Letter2[ Character ];
              '$', 'x', 'X':
                Begin
                 { Pascal style hex values are preceded by $ }
                 { C style hex values are preceded by 0x }
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid letter' );
                 {$EndIf}
                  Hex_Value := Code;
                  Exit;
                End;
            End; {case}
           { Exit if the value is too large }
            If ( Value > $FFF )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Value too large' );
                 {$EndIf}
                  Hex_Value := Code;
                  Exit;
                End;
           { Update the value }
            Value := ( Value shl 4 ) + My_Value
          End;
       { Everythings fine, so return clear error code }
        Hex_Value := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Hex value long.

    As previously defined.

***************************************)

    Function Hex_Value_Long( Data: String; Var Value: LongInt ): Word;
      Const
        Title = 'Hex_Value_Long';
      Var
        Code,
        My_Index: Word;
        My_Value: Byte;
        Character: Char;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' starting' );
       {$EndIf}
       { Remove all the spaces }
        Remove_All_Blanks( Data );
       { Initialize the returned value to zero }
        Value := 0;
        My_Value := 0;
       { For each character in the string do }
        For My_Index := 1 to Length( Data ) do
          Begin
            Code := My_Index;
            Character := Data[ Code ];
           { Convert the number or letter to a value }
            Case Character of
              '0' .. '9':
                My_Value := Look_Up_Number[ Character ];
              'A' .. 'F':
                My_Value := Look_Up_Letter[ Character ];
              'a' .. 'f':
                My_Value := Look_Up_Letter2[ Character ];
              '$', 'x', 'X':
                Begin
                 { Pascal style hex values are preceded by $ }
                 { C style hex values are preceded by 0x }
                End;
              else
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, invalid letter' );
                 {$EndIf}
                  Hex_Value_Long := Code;
                  Exit;
                End;
            End; {Case}
           { Exit if the value is too large }
            If ( Value > $FFFFFFF )
              then
                Begin
                 {$IfDef Trace}
                  TWriteLn( Trace_File, Title + ' exiting, Value too large' );
                 {$EndIf}
                  Hex_Value_Long := Code;
                  Exit;
                End;
           { and update the returned value }
            Value := ( Value shl 4 ) + My_Value;
          End;
       { Everythings fine so return clear code }
        Hex_Value_Long := 0;
       {$IfDef Trace}
        TWriteLn( Trace_File, Title + ' finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(**************************************

  Unit Main.

    Initialize the country info.

**************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'StrngUtl starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetUp( Trace_File, 'StrngUtl.Txt', 'Unit starting' );
   {$EndIf}
    Get_Country_Info;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'StrngUtl started' );
   {$EndIf}
  End.


