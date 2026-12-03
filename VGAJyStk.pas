(*****************************************************************************

 Joystick interface modeled after svgalibs keyboard and mouse interfaces
 Copyright 1998 Daniel Engström <daniel.engstrom@riksnett.no>
 Partly based on code from
 joystick-0.7.3 Copyright (C) 1992, 1993 Author C. Smith
 and
 joystick-1.0.6 Copyright (C) 1997 Vojtech Pavlik

 Extension and modifications. Multiple joystick support, VC switching,
 etc. Michael Weller <eowmob@exp-math.uni-essen.de>.

 Translated to Pascal by P. Renaud.

   Compilers:
     Virtual Pascal versions 2.1+
     Free Pascal versions 2.5+

*****************************************************************************)

{ event for joystick handlers }

Unit VGAJyStk;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfNDef Linux}
    This library is meant for Linux only.
   {$EndIf}

    Const
      Joy_EventButtonDown = 1;
      Joy_EventButtonUp = 2;
      Joy_EventAxis = 3;

    Type
     {$IfDef VirtualPascal}
      {&Cdecl+}
     {$EndIf}

     { typedef void (*__joystick_output) (const char *msg) }

(*
 file is a struct FILE to output calibration instructions to,
 set to NULL to skip calibration
*)

      __Joystick_Output = Procedure( MSG: PChar );
       {$IfNDef VirtualPascal} CdeCl; {$EndIf}

     { typedef void (*__joystick_handler) (int event, int number, char value, int joydev); }

(*
  event - event type; see above
  number - the axis or button number for this event 0=x axis or button 1, etc.
  value - value for axis events -128 - 0 - +127
*)

      __Joystick_Handler = Procedure( Event, Number: LongInt; Value: Byte; JoyDev: LongInt );
       {$IfNDef VirtualPascal} Cdecl; {$EndIf}

     {$IfDef VirtualPascal}
      {&Cdecl-}
     {$EndIf}

{ int joystick_init(int joydev, __joystick_output jo); }

    Function Joystick_Init( JoyDev: LongInt; Jo: __Joystick_Output ): LongInt; Cdecl;

(* This is guaranteed not to collide with any user definition *)

{ define JOY_CALIB_STDOUT ((__joystick_output)(void *)joystick_init) }

    Const
      Joy_Calib_StdOut: __JoyStick_Output = Nil;

{ void joystick_close(int joydev); }

    Procedure JoyStick_Close( JoyDev: LongInt ); Cdecl;

(* polls the joystick and calls the eventhandler *)

{ int joystick_update(void);}

    Function Joystick_Update: LongInt; Cdecl;

{void joystick_sethandler(int joydev, __joystick_handler jh); }

    Procedure JoyStick_SetHandler( JoyDev: LongInt; JH: __Joystick_Handler ); Cdecl;

{void joystick_setdefaulthandler(int joydev); }

    Procedure JoyStick_SetDefaultHandler( JoyDev: LongInt ); Cdecl;

{char joystick_getnumaxes(int joydev); }

    Function JoyStick_GetNumAxes( JoyDev: LongInt ): Byte; Cdecl;

{char joystick_getnumbuttons(int joydev); }

    Function JoyStick_GetNumButtons( JoyDev: LongInt ): Byte; Cdecl;

(* querys the default handler if used *)

{char joystick_getaxis(int joydev, int a);}

    Function JoyStick_GetAxis( JoyDev, A: LongInt ): Byte; Cdecl;

{char joystick_getbutton(int joydev, int b);}

    Function JoyStick_GetButton( JoyDev, B: LongInt ): Byte; Cdecl;

{#define joystick_button1(i) joystick_getbutton(i, 0) }

    Function JoyStick_Button1( JoyDev: LongInt ): Byte;

{#define joystick_button2(i) joystick_getbutton(i, 1) }

    Function JoyStick_Button2( JoyDev: LongInt ): Byte;

{#define joystick_button3(i) joystick_getbutton(i, 2) }

    Function JoyStick_Button3( JoyDev: LongInt ): Byte;

{#define joystick_button4(i) joystick_getbutton(i, 3) }

    Function JoyStick_Button4( JoyDev: LongInt ): Byte;

{#define joystick_getb1() joystick_getbutton(0, 0) }

    Function JoyStick_GetB1: Byte;

{#define joystick_getb2() joystick_getbutton(0, 1) }

    Function JoyStick_GetB2: Byte;

{#define joystick_getb3() joystick_getbutton(0, 2) }

    Function JoyStick_GetB3: Byte;

{#define joystick_getb4() joystick_getbutton(0, 3) }

    Function JoyStick_GetB4: Byte;

{#define joystick_x(i) joystick_getaxis(i, 0) }

    Function JoyStick_X( JoyDev: LongInt ): Byte;

{#define joystick_y(i) joystick_getaxis(i, 1) }

    Function JoyStick_Y( JoyDev: LongInt ): Byte;

{#define joystick_z(i) joystick_getaxis(i, 2) }

    Function JoyStick_Z( JoyDev: LongInt ): Byte;

{#define joystick_getx() joystick_getaxis(0, 0) }

    Function JoyStick_GetX: Byte;

{#define joystick_gety() joystick_getaxis(0, 1) }

    Function JoyStick_GetY: Byte;

{#define joystick_getz() joystick_getaxis(0, 2) }

    Function JoyStick_GetZ: Byte;

{----------------------------------------------------------------------------}

  Implementation

    Function Joystick_Init( JoyDev: LongInt; Jo: __Joystick_Output ): LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      External 'VGA' name 'joystick_init';

    Procedure JoyStick_Close( JoyDev: LongInt );
     {$IfDef FreePascal} Cdecl; {$EndIf}
      External 'VGA' name 'joystick_close';

    Function Joystick_Update: LongInt;
     {$IfDef FreePascal} Cdecl; {$EndIf}
      External 'VGA' name 'joystick_update';

    Procedure JoyStick_SetHandler( JoyDev: LongInt; JH: __Joystick_Handler );
     {$IfDef FreePascal} Cdecl; {$EndIf}
      External 'VGA' name 'joystick_sethandler';

    Procedure JoyStick_SetDefaultHandler( JoyDev: LongInt );
     {$IfDef FreePascal} Cdecl; {$EndIf}
      External 'VGA' name 'joystick_setdefaulthandler';

    Function JoyStick_GetNumAxes( JoyDev: LongInt ): Byte;
     {$IfDef FreePascal} Cdecl; {$EndIf}
       External 'VGA' name 'joystick_getnumaxes';

    Function JoyStick_GetNumButtons( JoyDev: LongInt ): Byte;
     {$IfDef FreePascal} Cdecl; {$EndIf}
       External 'VGA' name 'joystick_getnumbuttons';

    Function JoyStick_GetAxis( JoyDev, A: LongInt ): Byte;
     {$IfDef FreePascal} Cdecl; {$EndIf}
       External 'VGA' name 'joystick_getaxis';

    Function JoyStick_GetButton( JoyDev, B: LongInt ): Byte;
     {$IfDef FreePascal} Cdecl; {$EndIf}
       External 'VGA' name 'joystick_getbutton';

{----------------------------------------------------------------------------}

    Function JoyStick_Button1( JoyDev: LongInt ): Byte;
      Begin
        JoyStick_Button1 := JoyStick_GetButton( JoyDev, 0 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_Button2( JoyDev: LongInt ): Byte;
      Begin
        JoyStick_Button2 := JoyStick_GetButton( JoyDev, 1 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_Button3( JoyDev: LongInt ): Byte;
      Begin
        JoyStick_Button3 := JoyStick_GetButton( JoyDev, 2 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_Button4( JoyDev: LongInt ): Byte;
      Begin
        JoyStick_Button4 := JoyStick_GetButton( JoyDev, 3 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_GetB1: Byte;
      Begin
        JoyStick_GetB1 := JoyStick_GetButton( 0, 0 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_GetB2: Byte;
      Begin
        JoyStick_GetB2 := JoyStick_GetButton( 0, 1 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_GetB3: Byte;
      Begin
        JoyStick_GetB3 := JoyStick_GetButton( 0, 2 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_GetB4: Byte;
      Begin
        JoyStick_GetB4 := JoyStick_GetButton( 0, 3 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_X( JoyDev: LongInt ): Byte;
      Begin
        JoyStick_X := JoyStick_GetAxis( JoyDev, 0 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_Y( JoyDev: LongInt ): Byte;
      Begin
        JoyStick_Y := JoyStick_GetAxis( JoyDev, 1 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_Z( JoyDev: LongInt ): Byte;
      Begin
        JoyStick_Z := JoyStick_GetAxis( JoyDev, 2 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_GetX: Byte;
      Begin
        JoyStick_GetX := JoyStick_GetAxis( 0, 0 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_GetY: Byte;
      Begin
        JoyStick_GetY := JoyStick_GetAxis( 0, 1 );
      End;

{----------------------------------------------------------------------------}

    Function JoyStick_GetZ: Byte;
      Begin
        JoyStick_GetZ := JoyStick_GetAxis( 0, 2 );
      End;

{----------------------------------------------------------------------------}

  End.


