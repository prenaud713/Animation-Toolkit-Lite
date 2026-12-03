(*****************************************************************************

  Copyright (C) 1995, 1996 Microsoft Corporation.  All Rights Reserved.

  File:    DSound.H ( Version 3 )
  Content: DirectSound include file.

  Translated to Object Pascal by P. Renaud

  Compilers:
    Virtual Pascal versions 2.1+
    Free Pascal versions 2.6+
    Delphi versions 4+
    Speed Pascal versions 1.5+

  Platforms:
    Windows (32/64).

*****************************************************************************)

Unit DSound;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfNDef WindowsAll}
    Error, This operating system does not use direct-sound.
   {$EndIf}

    Uses
    {$IfDef SpeedPascal}
      WinDef,
      WinBase;
     {$Else}
      Windows;
     {$EndIf}

    Type
     { Extra types from other units }
      IUnknown = Pointer;
      PGUID = ^TGUID;
      TGUID = packed Record
                D1: DWord;
                D2,
                D3: Word;
                D4: packed Array [ 0 .. 7 ] of Byte
              End;
      GUID = TGUID;
      LPWaveFormatEX = Pointer;
      D3DValue = Single;
      D3DVector = packed Record
                    Case Byte of
                      0: ( X, Y, Z: D3DValue );
                      1: ( DVX, DVY, DVZ: D3DValue );
                  End;
     {$IfDef Delphi}
      LPVoid = Pointer;
     {$EndIf}
     {$IfDef SpeedPascal}
      HResult = LongWord;
      WideChar = packed Record
                   Case Boolean of
                     True:( A: packed Array [ 0 .. 1 ] of Char );
                     False:( B: Integer );
                 End;
      PWideChar = ^WideChar;
      AnsiChar = Char;
      PAnsiChar = ^AnsiChar;
      LPVoid = Pointer;
     {$EndIf}

    Const
     {$IfDef SpeedPascal}
      E_Fail = -2147467259;
      E_InvalidArg = -2147024809;
      E_OutOfMemory = -2147024882;
      E_NotImpl = -2147467263;
      Class_E_NoAggregation = -2147221232;
     {$EndIf}
      _FACDS = $878;

    Const
     { Direct Sound Component GUID   47D4D946-62E8-11cf-93BC-444553540000 }
      ClSID_DirectSound: TGUID = ( D1:$47d4d946; D2:$62e8; D3:$11cf; D4:( $93, $bc, $44, $45, $53, $54, $0, $0 ) );

     { DirectSound 279afa83-4981-11ce-a521-0020af0be560 }
      IID_IDirectSound: TGUID = ( D1:$279AFA83; D2:$4981; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );

     { DirectSoundBuffer 279afa85-4981-11ce-a521-0020af0be560 }
      IID_IDirectSoundBuffer: TGUID = ( D1:$279AFA85; D2:$4981; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );

     { DirectSound3DListener 279afa84-4981-11ce-a521-0020af0be560 }
      IID_IDirectSound3DListener: TGUID = ( D1:$279AFA84; D2:$4981; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );

     { DirectSound3DBuffer 279afa86-4981-11ce-a521-0020af0be560 }
      IID_IDirectSound3DBuffer: TGUID = ( D1:$279AFA86; D2:$4981; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );

(***************************************

   Structures...

***************************************)

    Type
      IDirectSound = ^IDirectSound_Interface;
      IDirectSound_Interface = ^IDirectSound_Structure;
      IDirectSoundBuffer = ^IDirectSoundBuffer_Interface;
      IDirectSoundBuffer_Interface = ^IDirectSoundBuffer_Structure;
      IDirectSound3dListener = ^IDirectSound3DListener_Interface;
      IDirectSound3DListener_Interface = ^IDirectSound3DListener_Structure;
      IDirectSound3dBuffer = ^IDirectSound3dBuffer_Interface;
      IDirectSound3dBuffer_Interface = ^IDirectSound3DBuffer_Structure;

      DSCaps = packed Record
                 dwSize,
                 dwFlags,
                 dwMinSecondarySampleRate,
                 dwMaxSecondarySampleRate,
                 dwPrimaryBuffers,
                 dwMaxHwMixingAllBuffers,
                 dwMaxHwMixingStaticBuffers,
                 dwMaxHwMixingStreamingBuffers,
                 dwFreeHwMixingAllBuffers,
                 dwFreeHwMixingStaticBuffers,
                 dwFreeHwMixingStreamingBuffers,
                 dwMaxHw3DAllBuffers,
                 dwMaxHw3DStaticBuffers,
                 dwMaxHw3DStreamingBuffers,
                 dwFreeHw3DAllBuffers,
                 dwFreeHw3DStaticBuffers,
                 dwFreeHw3DStreamingBuffers,
                 dwTotalHwMemBytes,
                 dwFreeHwMemBytes,
                 dwMaxContigFreeHwMemBytes,
                 dwUnlockTransferRateHwBuffers,
                 dwPlayCpuOverheadSwBuffers,
                 dwReserved1,
                 dwReserved2: DWord;
               End;
      _DSCaps = DSCaps;
      LPDSCaps = ^DSCaps;

      DSBCaps = packed Record
                  dwSize,
                  dwFlags,
                  dwBufferBytes,
                  dwUnlockTransferRate,
                  dwPlayCpuOverhead: DWord;
                End;
      _DSBCaps = DSBCaps;
      LPDSBCaps = ^DSBCaps;

      DSBufferDesc = packed Record
                       dwSize,
                       dwFlags,
                       dwBufferBytes,
                       dwReserved: DWord;
                       lpwfxFormat: LPWaveFormatEX;
                     End;
      _DSBufferDesc = DSBufferDesc;
      LPDSBufferDesc = ^DSBufferDesc;

      DS3DBuffer = packed Record
                     dwSize: DWord;
                     vPosition,
                     vVelocity: D3DVector;
                     dwInsideConeAngle,
                     dwOutsideConeAngle: DWord;
                     vConeOrientation: D3DVector;
                     lConeOutsideVolume: LongInt;
                     flMinDistance,
                     flMaxDistance: D3DValue;
                     dwMode: DWord
                   End;
      _DS3DBuffer = DS3DBuffer;
      LPDS3DBuffer = ^DS3DBuffer;

      DS3DListener = packed Record
                       dwSize: DWord;
                       vPosition,
                       vVelocity,
                       vOrientFront,
                       vOrientTop: D3DVector;
                       flDistanceFactor,
                       flRolloffFactor,
                       flDopplerFactor: D3DValue;
                     End;
      _DS3DListener = DS3DListener;
      LPDS3DListener = ^DS3DListener;

      LPLPVoid = ^LPVoid;

     {$IfDef VirtualPascal}
     {&StdCall+}
     {$EndIf}
      LPDSENumCallBackW = Function( GUID: PGUID; LPWStr1, LPWStr2: PWideChar; LPVoid: Pointer ): Bool;
       {$IfDef SpeedPascal}
        APIEntry;
       {$Else}
       {$IfDef VirtualPascal}
        {&StdCall-}
       {$Else}
        StdCall;
       {$EndIf} {VP}
       {$EndIf} {SP}

     {$IfDef VirtualPascal}
     {&StdCall+}
     {$EndIf}
      LPDSENumCallBackA = Function( GUID: PGUID; LPStr1, LPStr2: PAnsiChar; LPVoid: Pointer ): Bool;
       {$IfDef SpeedPascal}
        APIEntry;
       {$Else}
       {$IfDef VirtualPascal}
        {&StdCall-}
       {$Else}
        StdCall;
       {$EndIf} {VP}
       {$EndIf} {SP}

     {$IfDef UniCode}
      LPDSeNumCallBack = LPDSENumCallBackW;
     {$Else}
      LPDSeNumCallBack = LPDSENumCallBackA;
     {$EndIf}

(***************************************

  IDirectSound

***************************************)

      IDirectSound_Structure = packed Record
                                {$IfDef VirtualPascal}
                                {&StdCall+}
                                { IUnknown methods }
                                 QueryInterface: Function( It_Self: IDirectSound; Const RIID: TGUID; Var Obj ): HResult;
                                 AddRef: Function( It_Self: IDirectSound ): HResult;
                                 Release: Function( It_Self: IDirectSound ): HResult;
                                { IDirectSound methods }
                                 CreateSoundBuffer: Function( It_Self: IDirectSound; Const Desc: DSBufferDesc; Var Buffer: IDirectSoundBuffer; pUnkOutter: IUnknown ): HResult;
                                 GetCaps: Function( It_Self: IDirectSound; Var Caps: DSCaps ): HResult;
                                 DuplicateSoundBuffer: Function( It_Self: IDirectSound; Original: IDirectSoundBuffer; Var Duplicate: IDirectSoundBuffer ): HResult;
                                 SetCooperativeLevel: Function( It_Self: IDirectSound; Handle: HWND; Level: DWord ): HResult;
                                 Compact: Function( It_Self: IDirectSound ): HResult;
                                 GetSpeakerConfig: Function( It_Self: IDirectSound; Var Config: DWord ): HResult;
                                 SetSpeakerConfig: Function( It_Self: IDirectSound; Config: DWord ): HResult;
                                 Initialize: Function( It_Self: IDirectSound; Value: PGUID  ): HResult;
                                {&StdCall-}
                                {$Else}
                                 QueryInterface: Function( It_Self: IDirectSound; Const RIID: TGUID; Var Obj ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 AddRef: Function( It_Self: IDirectSound ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 Release: Function( It_Self: IDirectSound ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 CreateSoundBuffer: Function( It_Self: IDirectSound; Const Desc: DSBufferDesc; Var Buffer: IDirectSoundBuffer; pUnkOutter: IUnknown ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 GetCaps: Function( It_Self: IDirectSound; Var Caps: DSCaps ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 DuplicateSoundBuffer: Function( It_Self: IDirectSound; Original: IDirectSoundBuffer; Var Duplicate: IDirectSoundBuffer ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 SetCooperativeLevel: Function( It_Self: IDirectSound; Handle: HWND; Level: DWord ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 Compact: Function( It_Self: IDirectSound ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 GetSpeakerConfig: Function( It_Self: IDirectSound; Var Config: DWord ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 SetSpeakerConfig: Function( It_Self: IDirectSound; Config: DWord ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                 Initialize: Function(It_Self: IDirectSound; Value: PGUID  ): HResult;
                                  {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                {$EndIf} {VP}
                               End;

(***************************************

  IDirectSoundBuffer

***************************************)

      IDirectSoundBuffer_Structure = packed Record
                                      {$IfDef VirtualPascal}
                                      {&StdCall+}
                                      { IUnknown methods }
                                       QueryInterface: Function( It_Self: IDirectSoundBuffer; Const RIID: TGUID; Var Obj ): HResult;
                                       AddRef: Function( It_Self: IDirectSoundBuffer ): HResult;
                                       Release: Function( It_Self: IDirectSoundBuffer ): HResult;
                                      { IDirectSoundBuffer methods }
                                       GetCaps: Function( It_Self: IDirectSoundBuffer; Var Caps: DSBCAPS ): HResult;
                                       GetCurrentPosition: Function( It_Self: IDirectSoundBuffer; Var CapturePosigion, ReadPosition: DWord ): HResult;
                                       GetFormat: Function( It_Self: IDirectSoundBuffer; Format: LPWaveFormatEX; Size: DWord; Var SizeWritten: DWord ): HResult;
                                       GetVolume: Function( It_Self: IDirectSoundBuffer; Var Volumn: LongInt ): HResult;
                                       GetPan: Function( It_Self: IDirectSoundBuffer; Var Pan: LongInt ): HResult;
                                       GetFrequency: Function( It_Self: IDirectSoundBuffer; Var Frequency: DWord ): HResult;
                                       GetStatus: Function( It_Self: IDirectSoundBuffer; Var Status: DWord ): HResult;
                                       Initialize: Function( It_Self: IDirectSoundBuffer; DirectSound: IDirectSound; Var BufferDesc: DSBufferDesc ): HResult;
                                       Lock: Function( It_Self: IDirectSoundBuffer; WriteCursor, WriteByes: DWord; Var AudioPoint1; Var Size1: DWord; Var AudioPoint2; Var Size2: DWord; Flags: DWord ): HResult;
                                       Play: Function( It_Self: IDirectSoundBuffer; Value1, Value2, Flags: DWord ): HResult;
                                       SetCurrentPosition: Function( It_Self: IDirectSoundBuffer; Position: DWord ): HResult;
                                       SetFormat: Function( It_Self: IDirectSoundBuffer; Format: LPWaveFormatEX ): HResult;
                                       SetVolume: Function( It_Self: IDirectSoundBuffer; Volume: LongInt ): HResult;
                                       SetPan: Function( It_Self: IDirectSoundBuffer; Pan: LongInt ): HResult;
                                       SetFrequency: Function( It_Self: IDirectSoundBuffer; Frequency: DWord ): HResult;
                                       Stop: Function( It_Self: IDirectSoundBuffer ): HResult;
                                       Unlock: Function( It_Self: IDirectSoundBuffer; AudioPart1: LPVOID; Size1: DWord; AudioPart2: LPVOID; Size2: DWord ): HResult;
                                       Restore: Function( It_Self: IDirectSoundBuffer ): HResult;
                                      {&StdCall-}
                                      {$Else}
                                       QueryInterface: Function( It_Self: IDirectSoundBuffer; Const RIID: TGUID; Var Obj ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       AddRef: Function( It_Self: IDirectSoundBuffer ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       Release: Function( It_Self: IDirectSoundBuffer ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       GetCaps: Function( It_Self: IDirectSoundBuffer; Var Caps: DSBCAPS ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       GetCurrentPosition: Function( It_Self: IDirectSoundBuffer; Var CapturePosigion, ReadPosition: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       GetFormat: Function( It_Self: IDirectSoundBuffer; Format: LPWaveFormatEX; Size: DWord; Var SizeWritten: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       GetVolume: Function( It_Self: IDirectSoundBuffer; Var Volumn: LongInt ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       GetPan: Function( It_Self: IDirectSoundBuffer; Var Pan: LongInt ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       GetFrequency: Function( It_Self: IDirectSoundBuffer; Var Frequency: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       GetStatus: Function( It_Self: IDirectSoundBuffer; Var Status: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       Initialize: Function( It_Self: IDirectSoundBuffer; DirectSound: IDirectSound; Var BufferDesc: DSBufferDesc ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       Lock: Function( It_Self: IDirectSoundBuffer; WriteCursor, WriteByes: DWord; Var AudioPoint1; Var Size1: DWord; Var AudioPoint2; Var Size2: DWord; Flags: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       Play: Function( It_Self: IDirectSoundBuffer; Value1, Value2, Flags: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       SetCurrentPosition: Function( It_Self: IDirectSoundBuffer; Position: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       SetFormat: Function( It_Self: IDirectSoundBuffer; Format: LPWaveFormatEX ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       SetVolume: Function( It_Self: IDirectSoundBuffer; Volume: LongInt ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       SetPan: Function( It_Self: IDirectSoundBuffer; Pan: LongInt ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       SetFrequency: Function( It_Self: IDirectSoundBuffer; Frequency: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       Stop: Function( It_Self: IDirectSoundBuffer ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       Unlock: Function( It_Self: IDirectSoundBuffer; AudioPart1: LPVOID; Size1: DWord; AudioPart2: LPVOID; Size2: DWord ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                       Restore: Function( It_Self: IDirectSoundBuffer ): HResult;
                                        {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                      {$EndIf} {VP}
                                     End;

(***************************************

  IDirectSound3DListener

***************************************)

      IDirectSound3DListener_Structure = packed Record
                                          {$IfDef VirtualPascal}
                                          {&StdCall+}
                                          { IUnknown methods }
                                           QueryInterface: Function( It_Self: IDirectSound3DListener; Const Riid: TGUID; Var Obj ): HResult;
                                           AddRef: Function( It_Self: IDirectSound3DListener ): ULong;
                                           Release: Function( It_Self: IDirectSound3DListener ): ULong;
                                          { IDirectSound3DListener methods }
                                           GetAllParameters: Function( It_Self: IDirectSound3DListener; Var Listener: DS3DListener ): HResult;
                                           GetDistanceFactor: Function( It_Self: IDirectSound3DListener; Var DistanceFactor: D3DValue ): HResult;
                                           GetDopplerFactor: Function( It_Self: IDirectSound3DListener; Var DopplerFactor: D3DValue ): HResult;
                                           GetOrientation: Function( It_Self: IDirectSound3DListener; Var Front, Top: D3DVector ): HResult;
                                           GetPosition: Function( It_Self: IDirectSound3DListener; Var Position: D3DVector ): HResult;
                                           GetRolloffFactor: Function( It_Self: IDirectSound3DListener; Var RollOff: D3DValue ): HResult;
                                           GetVelocity: Function( It_Self: IDirectSound3DListener; Var Velocity: D3DVector ): HResult;
                                           SetAllParameters: Function( It_Self: IDirectSound3DListener; Var Listener: DS3DListener; Apply: DWord ): HResult;
                                           SetDistanceFactor: Function( It_Self: IDirectSound3DListener; Distance: D3DValue; Apply: DWord ): HResult;
                                           SetDopplerFactor: Function( It_Self: IDirectSound3DListener; DopplerFactor: D3DValue; Apply: DWord ): HResult;
                                           SetOrientation: Function( It_Self: IDirectSound3DListener; XFront, YFront, ZFront, XTop, YTop, ZTop: D3DValue; Apply: DWord ): HResult;
                                           SetPosition: Function( It_Self: IDirectSound3DListener; X, Y, X: D3DValue; Apply: DWord ): HResult;
                                           SetRolloffFactor: Function( It_Self: IDirectSound3DListener; RollOffFactor: D3DValue; Apply: DWord ): HResult;
                                           SetVelocity: Function( It_Self: IDirectSound3DListener; X, Y, Z: D3DVALUE; Apply: DWord ): HResult;
                                           CommitDeferredSettings: Function( It_Self: IDirectSound3DListener ): HResult;
                                          {&StdCall-}
                                          {$Else}
                                           QueryInterface: Function( It_Self: IDirectSound3DListener; Const Riid: TGUID; Var Obj ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           AddRef: Function( It_Self: IDirectSound3DListener ): ULong;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           Release: Function( It_Self: IDirectSound3DListener ): ULong;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           GetAllParameters: Function( It_Self: IDirectSound3DListener; Var Listener: DS3DListener ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           GetDistanceFactor: Function( It_Self: IDirectSound3DListener; Var DistanceFactor: D3DValue ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           GetDopplerFactor: Function( It_Self: IDirectSound3DListener; Var DopplerFactor: D3DValue ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           GetOrientation: Function( It_Self: IDirectSound3DListener; Var Front, Top: D3DVector ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           GetPosition: Function( It_Self: IDirectSound3DListener; Var Position: D3DVector ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           GetRolloffFactor: Function( It_Self: IDirectSound3DListener; Var RollOff: D3DValue ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           GetVelocity: Function( It_Self: IDirectSound3DListener; Var Velocity: D3DVector ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           SetAllParameters: Function( It_Self: IDirectSound3DListener; Var Listener: DS3DListener; Apply: DWord ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           SetDistanceFactor: Function( It_Self: IDirectSound3DListener; Distance: D3DValue; Apply: DWord ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           SetDopplerFactor: Function( It_Self: IDirectSound3DListener; DopplerFactor: D3DValue; Apply: DWord ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           SetOrientation: Function( It_Self: IDirectSound3DListener; XFront, YFront, ZFront, XTop, YTop, ZTop: D3DValue; Apply: DWord ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           SetPosition: Function( It_Self: IDirectSound3DListener; X, Y, Z: D3DValue; Apply: DWord ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           SetRolloffFactor: Function( It_Self: IDirectSound3DListener; RollOffFactor: D3DValue; Apply: DWord ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           SetVelocity: Function( It_Self: IDirectSound3DListener; X, Y, Z: D3DVALUE; Apply: DWord ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                           CommitDeferredSettings: Function( It_Self: IDirectSound3DListener ): HResult;
                                            {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                          {$EndIf} {VP}
                                         End;

(***************************************

  IDirectSound3DBuffer

***************************************)

      IDirectSound3DBuffer_Structure = packed Record
                                        {$IfDef VirtualPascal}
                                        {&StdCall+}
                                        { IUnknown methods }
                                         QueryInterface: Function( It_Self: IDirectSound3DBuffer; Const RIID: TGUID; Var Obj ): HResult;
                                         AddRef: Function( It_Self: IDirectSound3DBuffer ): ULong;
                                         Release: Function( It_Self: IDirectSound3DBuffer ): ULong;
                                        { IDirectSound3DBuffer methods }
                                         GetAllParameters: Function( It_Self: IDirectSound3DBuffer; Var DS3DBuffer1: DS3DBuffer ): HResult;
                                         GetConeAngles: Function( It_Self: IDirectSound3DBuffer; Var Inside, Outside: DWord ): HResult;
                                         GetConeOrientation: Function( It_Self: IDirectSound3DBuffer; Var Orientation: D3DVector ): HResult;
                                         GetConeOutsideVolume: Function( It_Self: IDirectSound3DBuffer; Var Volume: LongInt ): HResult;
                                         GetMaxDistance: Function( It_Self: IDirectSound3DBuffer; Var Distance: D3DValue ): HResult;
                                         GetMinDistance: Function( It_Self: IDirectSound3DBuffer; Var Distance: D3DValue ): HResult;
                                         GetMode: Function( It_Self: IDirectSound3DBuffer; Var Mode: DWord ): HResult;
                                         GetPosition: Function( It_Self: IDirectSound3DBuffer; Var Position: D3DVector ): HResult;
                                         GetVelocity: Function( It_Self: IDirectSound3DBuffer; Var Velocity: D3DVector ): HResult;
                                         SetAllParameters: Function( It_Self: IDirectSound3DBuffer; Var Buffer: DS3DBuffer; Apply: DWord ): HResult;
                                         SetConeAngles: Function( It_Self: IDirectSound3DBuffer; Inside, Outside, Apply: DWord ): HResult;
                                         SetConeOrientation: Function( It_Self: IDirectSound3DBuffer; X, Y, Z: D3DValue; Apply: DWord ): HResult;
                                         SetConeOutsideVolume: Function( It_Self: IDirectSound3DBuffer; Volume: LongInt; Apply: DWord ): HResult;
                                         SetMaxDistance: Function( It_Self: IDirectSound3DBuffer; Distance: D3DValue; Apply: DWord ): HResult;
                                         SetMinDistance: Function( It_Self: IDirectSound3DBuffer; Distance: D3DValue; Apply: DWord ): HResult;
                                         SetMode: Function( It_Self: IDirectSound3DBuffer; Mode, Apply: DWord ): HResult;
                                         SetPosition: Function( It_Self: IDirectSound3DBuffer; X, Y, Z: D3DValue; Apply: DWord ): HResult;
                                         SetVelocity: Function( It_Self: IDirectSound3DBuffer; X, Y, Z: D3DValue; Apply: DWord ): HResult;
                                        {&StdCall-}
                                        {$Else}
                                         QueryInterface: Function( It_Self: IDirectSound3DBuffer; Const RIID: TGUID; Var Obj ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         AddRef: Function( It_Self: IDirectSound3DBuffer ): ULong;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         Release: Function( It_Self: IDirectSound3DBuffer ): ULong;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetAllParameters: Function( It_Self: IDirectSound3DBuffer; Var DS3DBuffer1: DS3DBuffer ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetConeAngles: Function( It_Self: IDirectSound3DBuffer; Var Inside, Outside: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetConeOrientation: Function( It_Self: IDirectSound3DBuffer; Var Orientation: D3DVector ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetConeOutsideVolume: Function( It_Self: IDirectSound3DBuffer; Var Volume: LongInt ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetMaxDistance: Function( It_Self: IDirectSound3DBuffer; Var Distance: D3DValue ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetMinDistance: Function( It_Self: IDirectSound3DBuffer; Var Distance: D3DValue ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetMode: Function( It_Self: IDirectSound3DBuffer; Var Mode: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetPosition: Function( It_Self: IDirectSound3DBuffer; Var Position: D3DVector ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         GetVelocity: Function( It_Self: IDirectSound3DBuffer; Var Velocity: D3DVector ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetAllParameters: Function( It_Self: IDirectSound3DBuffer; Var Buffer: DS3DBuffer; Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetConeAngles: Function( It_Self: IDirectSound3DBuffer; Inside, Outside, Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetConeOrientation: Function( It_Self: IDirectSound3DBuffer; X, Y, Z: D3DValue; Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetConeOutsideVolume: Function( It_Self: IDirectSound3DBuffer; Volume: LongInt; Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetMaxDistance: Function( It_Self: IDirectSound3DBuffer; Distance: D3DValue; Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetMinDistance: Function( It_Self: IDirectSound3DBuffer; Distance: D3DValue; Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetMode: Function( It_Self: IDirectSound3DBuffer; Mode, Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetPosition: Function( It_Self: IDirectSound3DBuffer; X, Y, Z: D3DValue; Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                         SetVelocity: Function( It_Self: IDirectSound3DBuffer; X, Y, Z: D3DValue; Apply: DWord ): HResult;
                                          {$IfDef SpeedPascal} APIEntry; {$Else} StdCall; {$EndIf}
                                        {$EndIf} {VP}
                                       End;

    Var
     {$IfDef VirtualPascal} {&StdCall+} {$EndIf}
      DirectSoundCreate: Function( GUID: PGUID; Var PPDS: IDirectSound; PUnkOuter: IUnknown ): HResult;
       {$IfDef SpeedPascal} APIEntry; {$Else} {$IfDef VirtualPascal} {&StdCall-} {$Else} StdCall; {$EndIf} {$EndIf}

     {$IfDef VirtualPascal} {&StdCall+} {$EndIf}
      DirectSoundEnumerateW: Function( LPCallBack: LPDSENumCallBackW; LPContext: LPVoid ): HResult;
       {$IfDef SpeedPascal} APIEntry; {$Else} {$IfDef VirtualPascal} {&StdCall-} {$Else} StdCall; {$EndIf} {$EndIf}

     {$IfDef VirtualPascal} {&StdCall+} {$EndIf}
      DirectSoundEnumerateA: Function( LPCallBack: LPDSENumCallBackA; LPContest: LPVoid ): HResult;
       {$IfDef SpeedPascal} APIEntry; {$Else} {$IfDef VirtualPascal} {&StdCall-} {$Else} StdCall; {$EndIf} {$EndIf}

     {$IfDef VirtualPascal} {&StdCall+} {$EndIf}
      DirectSoundEnumerate: Function( LPCallBack: LPDSENumCallBack; LPContest: LPVoid ): HResult;
       {$IfDef SpeedPascal} APIEntry; {$Else} {$IfDef VirtualPascal} {&StdCall-} {$Else} StdCall; {$EndIf} {$EndIf}

(***************************************

  Return Codes

***************************************)

    Const
      DS_OK = 0;
      Make_DSHResult = HResult( $88780000 );
     { The call failed because resources (such as a priority level) were already being used by another caller }
      DSErr_Allocated = Make_DSHResult + 10;
     { The control (vol,pan,etc.) requested by the caller is not available }
      DSErr_ControlUnavail = Make_DSHResult + 30;
     { An invalid parameter was passed to the returning function }
      DSErr_InvalidParam = E_InvalidArg;
     { This call is not valid for the current state of this object }
      DSErr_InvalidCall = Make_DSHResult + 50;
     { An undetermined error occured inside the DSound subsystem }
      DSErr_Generic = E_Fail;
     { The caller does not have the priority level required for the function to succeed. }
      DSErr_PrioLevelNeeded = Make_DSHResult + 70;
     { The DSound subsystem couldn't allocate sufficient memory to complete the caller's request. }
      DSErr_OutOfMemory = E_OutOfMemory;
     { The specified WAVE format is not supported }
      DSErr_BadFormat = Make_DSHResult + 100;
     { The function called is not supported at this time }
      DSErr_Unsupported = E_NotImpl;
     { No sound driver is available for use }
      DSErr_NoDriver = Make_DSHResult + 120;
     { This object is already initialized }
      DSErr_AlreadyInitialized = Make_DSHResult + 130;
     { This object does not support aggregation }
      DSErr_NoAggregation = Class_E_NoAggregation;
     { The buffer memory has been lost, and must be Restored. }
      DSErr_BufferLost = Make_DSHResult + 150;
     { Another app has a higher priority level, preventing this call from succeeding. }
      DSErr_OtherAppHasPrio = Make_DSHResult + 160;
     { The Initialize() member on the Direct Sound Object has not been called or called successfully before calls to other members. }
      DSErr_Uninitialized = Make_DSHResult + 170;

(***************************************

  Flags...

***************************************)

      DSCaps_PrimaryMono = $01;
      DSCaps_PrimaryStereo = $02;
      DSCaps_Primary8Bit = $04;
      DSCaps_Primary16Bit = $08;
      DSCaps_ContinuousRate = $010;
      DSCaps_EmulDriver = $020;
      DSCaps_Certified = $040;
      DSCaps_SecondaryMono = $0100;
      DSCaps_SecondaryStereo = $0200;
      DSCaps_Secondary8Bit = $0400;
      DSCaps_Secondary16Bit = $0800;

      DSBPlay_Looping = $01;

      DSBStatus_Playing = $01;
      DSBStatus_BufferLost = $02;
      DSBStatus_Looping = $04;

      DSBLock_FromWriteCursor = $01;

      DSSCL_Normal = 1;
      DSSCL_Priority = 2;
      DSSCL_Exclusive = 3;
      DSSCL_WritePrimary = 4;

     { flags for IDirectSound3DBuffer::SetMode }
      DS3DMode_Normal = 0;     { default must be 0 }
      DS3DMode_HeadRelative = 1;
      DS3DMode_Disable = 2;

     { flags for dwApply parameter of some 3D functions }
      DS3D_Immediate = 0;
      DS3D_Deferred = 1;

     { default values for 3d factors }
      DS3D_DefaultDistanceFactor = 1.0;
      DS3D_DefaultRollOffFactor = 1.0;
      DS3D_DefaultDopplerFactor = 1.0;

      DSBCaps_PrimaryBuffer = $01;
      DSBCaps_Static = $02;
      DSBCaps_LocHardward = $04;
      DSBCaps_LocSoftware = $08;
      DSBCaps_CTRL3D = $010;
      DSBCaps_CTRLFrequency = $020;
      DSBCaps_CTRLPan = $040;
      DSBCaps_CTRLVolume = $080;
      DSBCaps_CTRLDefault = $0E0;  { Pan + volume + frequency. }
      DSBCaps_CTRLAll = $0F0;  { All control capabilities }
      DSBCaps_StickyFocus = $04000;
      DSBCaps_GlobalFocus = $08000;
      DSBCaps_GetCurrentPosition2 = $010000; { More accurate play cursor under emulation }

      DSSpeaker_HeadPhone = 1;
      DSSpeaker_Mono = 2;
      DSSpeaker_Quad = 3;
      DSSpeaker_Stereo = 4;
      DSSpeaker_Surround = 5;

{----------------------------------------------------------------------------}

  Implementation

    Var
     { This holds the old exit procedure }
      Old_Error_Procedure: Pointer;

     { This points to the dll module }
      DSoundDLL: HModule;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  New exit procedure.

    This procedure frees up the unit's
    system resources.

***************************************)

    Procedure New_Exit_Procedure; Far;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Error_Procedure;
       { Dispose of the library }
        FreeLibrary( DSoundDLL );
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure initializes the unit
    variables and library for use.

***************************************)

    Procedure Initialize;
      Var
        Hold1,
        Hold2,
        Hold3: Pointer;
      Begin
       {Initialize variables }
        DirectSoundCreate := Nil;
        DirectSoundEnumerateA := Nil;
        DirectSoundEnumerateW := Nil;
       { Load the library }
        DSoundDLL := LoadLibrary( 'DSound.Dll' );
       { Set up the exit procedure }
        Old_Error_Procedure := ExitProc;
        ExitProc := @New_Exit_Procedure;
       { Attempt to load the dll routines }
        Hold1 := GetProcAddress( DSoundDLL, 'DirectSoundCreate' );
        If Hold1 = Nil
          then
            RunError( GetLastError );
        Hold2 := GetProcAddress( DSoundDLL, 'DirectSoundEnumerateW' );
        If Hold2 = Nil
          then
            RunError( GetLastError );
        Hold3 := GetProcAddress( DSoundDLL, 'DirectSoundEnumerateA' );
        If Hold3 = Nil
          then
            RunError( GetLastError );
       { Assign the routines }
       {$IfDef FreePascal}
        Pointer( DirectSoundCreate ) := Hold1;
        Pointer( DirectSoundEnumerateW ) := Hold2;
        Pointer( DirectSoundEnumerateA ) := Hold3;
       {$Else}
        DirectSoundCreate := Hold1;
        DirectSoundEnumerateW := Hold2;
        DirectSoundEnumerateA := Hold3;
       {$EndIf} {FP}
       {$IfDef UniCode}
        DirectSoundEnumerate := DirectSoundEnumerateW;
       {$Else}
        DirectSoundEnumerate := DirectSoundEnumerateA;
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Initialize the unit for use.

***************************************)

  Begin
    Initialize;
  End.


