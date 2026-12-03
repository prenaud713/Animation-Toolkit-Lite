(*****************************************************************************

  Thread-Core
    Unit version 1.00

  This unit is used defines a variable used for splitting rendering routines
   into multiple threads.

  How it works:
    It determines how many processors are available.  Then when Calculate-
    threads is called, it determines how many threads should be used.

  Features:
    Simple in design for speed.

  Limitations:
    Doesn't take widths into account.

  Versions:
    1.00 - Original version.

  Authors:
    Paul Renaud - 2022.

  Dedication:
    To my friend Heather.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 2.6+
    Delphi versions 4+

  Systems:
    IBM OS/2, EComStation
    Linux Arm(32/64, Intel(32/64)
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

Unit TCore;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Var
     { This variable holds the number of active cpus }
      NThreads: Integer;

(***************************************

  Function:  Calculate threads.

    This function determines the number
    of threads to use for a sphere of
    the given height.

***************************************)

    Function Calculate_Threads( Height, Size: LongInt ): Word;

{----------------------------------------------------------------------------}

  Implementation

    Uses
      CheckCPU,
      ECodes;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Calculate threads.

    As previously defined.

***************************************)

    Function Calculate_Threads( Height, Size: LongInt ): Word;
      Var
        Use_Threads: LongInt;
      Begin
        Use_Threads := ( Height div Size );
        If Use_Threads < 2
          then
            Calculate_Threads := 2
          else
            If Use_Threads > NThreads
              then
                Calculate_Threads := NThreads
              else
                Calculate_Threads := Use_Threads;
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Determine amount of available
      processors.

***************************************)

  Begin
   { Calculate how many threads to allow }
    NThreads := Get_Active_CPUs;
   {$IfDef PTrace}
    WriteOut( 'TCore initialized' );
   {$EndIf}
  End.



