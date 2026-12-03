(*****************************************************************************

  Unit DirectDraw
    Unit version 1.42

  Purpose
    This unit holds the interface to use DirectDraw via Pascal.

  Features
    Combined version has ddraw.h and dvp.h combined.
    Will not stop the program if DirectDraw is unavailble.

  Limitations
    Not debuggable through step tracing.

  Versions
    1.0  - Portions based on the Delphi translation by Erik Unger and the
           original C headers.
    1.1  - Translated to object pascal by Paul Renaud.
    1.2  - Added debugging code to verify object sizes and adjusted sizes for
           debugging purposes.
    1.3  - Updated code to support Free Pascal compiler.
    1.31 - Updated code to use Trace unit.
    1.4  - Updated code to support Delphi and newer Free Pascal compilers.
    1.41 - Updated code for tracing.
    1.42 - Updated code to correct for structure size differences with
           Windows64.

  Copyright (C) 1994-1997 Microsoft Corporation.  All Rights Reserved.

  Compilers
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+
    Delphi versions 4+

  Systems
    Windows (32/64).

*****************************************************************************)

Unit DDraw;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfNDef WindowsAll}
    Error, this operating system does not use directX.
   {$EndIf}

   {$IfDef VirtualPascal}
    {$J+}  { Make constants writeable }
   {$EndIf} {VP}

    Uses
     {$IfDef SpeedPascal}
      WinGDI,
      WinDef,
      WinBase;
     {$Else}
      Windows;
     {$EndIf}

    Type
      PGUID = ^TGUID;
      TGUID = Packed record  { Size is 16 }
                D1: DWord;
                D2,
                D3: Word;
                D4: packed array[ 0 .. 7 ] of Byte;
              End;
      WideChar = Packed record  { Size is 2 }
                   Case Boolean of
                     True:( A: packed array [ 0 .. 1 ] of Char );
                     False:( B: SmallInt );
                 End;
      PWideChar = ^WideChar;
      IUnknown = Pointer;
     {$IfDef SpeedPascal}
      HResult = LongWord;  { Size is 4 }
      TLargeInteger = Packed record  { size is 8 }
                        Case Integer of
                          0:( LowPart: DWord; HighPart: LongInt );
                          1:( QuadPart: Comp );
                      End;
      THandle = Handle;       { Size if 4/8 }
      TRect = Rect;           { Size is 16 }
      AnsiChar = Char;        { Size is 1 }
      PAnsiChar = ^AnsiChar;  { Size is 4/8 }
     {$EndIf}

    Const
     { This flag defines if the DirectDraw unit was installed on the system }
      DirectDrawAvailable: Boolean = False;

     { This value holds the DirectDraw module and can also be used for
       determining if it's installed }
      DDrawDLL: HModule = 0;

     { These are not defined in the speed pascal units }
     {$IfDef SpeedPascal}
      E_Fail = -2147467259;
      E_InvalidArg = -2147024809;
      E_OutOfMemory = -2147024882;
      E_NotImpl = -2147467263;
     {$EndIf}

(***************************************

  Function:  DDErrorString.

    This function returns a string that
    coorresponds to the error-code which
    is passed to it.

***************************************)

    Function DDErrorString( Value: HResult ): String;

(***************************************

  Function:  MakeFourCC

    This function takes four characters
    and puts them together into a
    longWord.

***************************************)

    Function MakeFourCC( Ch0, Ch1, Ch2, Ch3: Char ): DWord;

    Const
     { FourCC codes for DX compressed-texture pixel formats }
      FourCC_DXT1 = 'DXT1';
      FourCC_DXT2 = 'DXT2';
      FourCC_DXT3 = 'DXT3';
      FourCC_DXT4 = 'DXT4';
      FourCC_DXT5 = 'DXT5';

     { GUIDS used by DirectDraw objects }
      CLSID_DirectDraw: TGUID = ( D1:$D7B70EE0; D2:$4340; D3:$11CF; D4:( $B0, $63, $0, $20, $AF, $C2, $CD, $35 ) );
      CLSID_DirectDraw7: TGUID = ( D1:$3c305196; D2:$50db; D3:$11d3; d4:( $9c, $fe, $0, $c0, $4f, $d9, $30, $c5 ) );
      CLSID_DirectDrawClipper: TGUID = ( D1:$593817A0; D2:$7DB3; D3:$11CF; D4:( $A2, $DE, $0, $AA, $0, $b9, $33, $56 ) );

     { space required to store ROP array }
      DD_ROP_Space = 256 div 32;

     { Size of the strings }
      MAX_DDDeviceID_String = 512;

     { Flags for the IDirectDraw4::GetDeviceIdentifier method }
     { This flag causes GetDeviceIdentifier to return information about the host
       (typically 2D) adapter in a system equipped with a stacked secondary 3D
       adapter. Such an adapter appears to the application as if it were part of
       the host adapter, but is typically physcially located on a separate card.
       The stacked secondary's information is returned when GetDeviceIdentifier's
       dwFlags field is zero, since this most accurately reflects the qualities
       of the DirectDraw object involved. }
      DDGDI_GetHostIdentifier = $01;

(***************************************

  DirectDraw Structures.

    Various structures used to invoke
    Direct Draw.

***************************************)

    Const
      NilGUID: TGUID = ( D1:0; D2:0; D3:0; D4:( 0, 0, 0, 0, 0, 0, 0, 0 ) );

    Type
      TRefGUID = Packed record  { Size is 4/8 }
                   Case Integer of
                     1:( guid: PGUID );
                     2:( dwFlags: DWord );
                 End;

      IDirectDraw = ^IDirectDraw_Interface;
      IDirectDraw2 = ^IDirectDraw2_Interface;
      IDirectDraw4 = ^IDirectDraw4_Interface;
      IDirectDraw7 = ^IDirectDraw7_Interface;
      IDirectDrawSurface = ^IDirectDrawSurface_Interface;
      IDirectDrawSurface2 = ^IDirectDrawSurface2_Interface;
      IDirectDrawSurface3 = ^IDirectDrawSurface3_Interface;
      IDirectDrawSurface4 = ^IDirectDrawSurface4_Interface;
      IDirectDrawSurface7 = ^IDirectDrawSurface7_Interface;
      IDirectDrawPalette = ^IDirectDrawPalette_Interface;
      IDirectDrawClipper = ^IDirectDrawClipper_Interface;
      IDirectDrawColorControl = ^IDirectDrawColorControl_Interface;
      IDirectDrawGammaControl = ^IDirectDrawGammaControl_Interface;

     { Generic pixel format with 8-bit RGB and alpha components }
      PDDARGB = ^TDDARGB;
      TDDARGB = Packed record  { Size is 4 }
                  Blue,
                  Green,
                  Red,
                  Alpha: Byte;
                End;

     { This version of the structure remains for backwards source compatibility.
       The DDARGB structure is the one that should be used for all DirectDraw APIs. }
      PDDRGBA = ^TDDRGBA;
      TDDRGBA = Packed record  { Size is 4 }
                  Red,
                  Green,
                  Blue,
                  Alpha: Byte;
                End;
     { TDDColorKey }
      PDDColorKey = ^TDDColorKey;
      TDDColorKey = Packed record  { Size is 8 }
                     { low boundary of color space that is to be treated as Color Key, inclusive }
                      dwColorSpaceLowValue,
                     { high boundary of color space that is to be treated as Color Key, inclusive }
                      dwColorSpaceHighValue: DWord;
                    End;

      PDirectDrawSurface = IDirectDrawSurface;

     { TDDBltFx - Used to pass override information to the DirectDrawSurface callback Blt. }
      PDDBltFx = ^TDDBltFx;
      TDDBltFx = Packed record  { Size is 100/128 }
                   dwSize,                      { size of structure }
                   dwDDFx,                      { Fx operations }
                   dwROP,                       { Win32 raster operations }
                   dwDDROP,                     { operations new for DirectDraw }
                   dwRotationAngle,             { Rotation angle for blt }
                   dwZBufferOpCode,             { ZBuffer compares }
                   dwZBufferLow,                { Low limit of Z buffer }
                   dwZBufferHigh,               { High limit of Z buffer }
                   dwZBufferBaseDest,           { Destination base value }
                   dwZDestConstBitDepth: DWord; { Bit depth used to specify Z constant for destination }
                   Case integer of
                     0:( dwZDestConst: DWord );                { Constant to use as Z buffer for dest }
                     1:( lpDDSZBufferDest: PDirectDrawSurface; { Surface to use as Z buffer for dest }
                         dwZSrcConstBitDepth: DWord;           { Bit depth used to specify Z constant for source }
                        {$IfDef Windows64}
                         Filler1: DWord;
                        {$EndIf}
                         Case integer of
                           0:( dwZSrcConst: DWord );                { Constant to use as Z buffer for src }
                           1:( lpDDSZBufferSrc: PDirectDrawSurface; { Surface to use as Z buffer for src }
                               dwAlphaEdgeBlendBitDepth,            { Bit depth used to specify constant for alpha edge blend }
                               dwAlphaEdgeBlend,                    { Alpha for edge blending }
                               dwReserved,
                               dwAlphaDestConstBitDepth: DWord;     { Bit depth used to specify alpha constant for destination }
                               Case integer of
                                 0:( dwAlphaDestConst: DWord );          { Constant to use as Alpha Channel }
                                 1:( lpDDSAlphaDest: PDirectDrawSurface; { Surface to use as Alpha Channel }
                                     dwAlphaSrcConstBitDepth: DWord;     { Bit depth used to specify alpha constant for source }
                                    {$IfDef Windows64}
                                     Filler2: DWord;
                                    {$EndIf}
                                     Case integer of
                                       0:( dwAlphaSrcConst: DWord );          { Constant to use as Alpha Channel }
                                       1:( lpDDSAlphaSrc: PDirectDrawSurface; { Surface to use as Alpha Channel }
                                           Case integer of
                                             0:( dwFillColor: DWord );                   { color in RGB or Palettized }
                                             1:( dwFillDepth: DWord );                   { depth value for z-buffer }
                                             2:( dwFillPixel: DWord );                   { pixel value }
                                             3:( lpDDSPattern: PDirectDrawSurface;       { Surface to use as pattern }
                                                 ddckDestColorkey: TDDColorKey;          { DestColorkey override }
                                                 ddckSrcColorkey: TDDColorKey ) ) ) ) ); { SrcColorkey override }
                 End;

     { TDDSCaps }
      PDDSCaps = ^TDDSCaps;
      TDDSCaps = Packed record  { Size is 4 }
                   dwCaps: DWord; { capabilities of surface wanted }
                 End;

     { TDDOSCaps }
      PDDOSCaps = ^TDDOSCaps;
      TDDOSCaps = Packed record  { Size is 4 }
                    dwCaps: DWord; { capabilities of surface wanted }
                  End;

     { This structure is used internally by DirectDraw. }
      PDDSCapsEx = ^TDDSCapsEx;
      TDDSCapsEx = Packed record  { Size is 12 }
                     dwCaps2,
                     dwCaps3,
                     dwCaps4: DWord;
                   End;

     { TDDSCaps2 }
      PDDSCaps2 = ^TDDSCaps2;
      TDDSCaps2 = Packed Record  { Size is 16 }
                    dwCaps, { capabilities of surface wanted }
                    dwCaps2,
                    dwCaps3,
                    dwCaps4: DWord;
                  End;
     { TDDCaps }

     { This structure is the TDDCaps structure as it was in version 2 and 3 of Direct X.
       It is present for back compatability. }
      PDDCaps_DX3 = ^TDDCaps_DX3;
      TDDCaps_DX3 = Packed Record  { Size is 316 }
                      dwSize,                         { size of the DDDRIVERCaps structure }
                      dwCaps,                         { driver specific capabilities }
                      dwCaps2,                        { more driver specific capabilites }
                      dwCKeyCaps,                     { color key capabilities of the surface }
                      dwFxCaps,                       { driver specific stretching and effects capabilites }
                      dwFxAlphaCaps,                  { alpha driver specific capabilities }
                      dwPalCaps,                      { palette capabilities }
                      dwSVCaps,                       { stereo vision capabilities }
                      dwAlphaBltConstBitDepths,       { DDBD_2,4,8 }
                      dwAlphaBltPixelBitDepths,       { DDBD_1,2,4,8 }
                      dwAlphaBltSurfaceBitDepths,     { DDBD_1,2,4,8 }
                      dwAlphaOverlayConstBitDepths,   { DDBD_2,4,8 }
                      dwAlphaOverlayPixelBitDepths,   { DDBD_1,2,4,8 }
                      dwAlphaOverlaySurfaceBitDepths, { DDBD_1,2,4,8 }
                      dwZBufferBitDepths,             { DDBD_8,16,24,32 }
                      dwVidMemTotal,                  { total amount of video memory }
                      dwVidMemFree,                   { amount of free video memory }
                      dwMaxVisibleOverlays,           { maximum number of visible overlays }
                      dwCurrVisibleOverlays,          { current number of visible overlays }
                      dwNumFourCCCodes,               { number of four cc codes }
                      dwAlignBoundarySrc,             { source rectangle alignment }
                      dwAlignSizeSrc,                 { source rectangle byte size }
                      dwAlignBoundaryDest,            { dest rectangle alignment }
                      dwAlignSizeDest,                { dest rectangle byte size }
                      dwAlignStrideAlign: DWord;      { stride alignment }
                      dwRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported }
                      ddsCaps: TDDSCaps;              { TDDSCaps structure has all the general capabilities }
                      dwMinOverlayStretch,            { minimum overlay stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxOverlayStretch,            { maximum overlay stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMinLiveVideoStretch,          { minimum live video stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxLiveVideoStretch,          { maximum live video stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMinHwCodecStretch,            { minimum hardware codec stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxHwCodecStretch,            { maximum hardware codec stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwReserved1,                    { reserved }
                      dwReserved2,                    { reserved }
                      dwReserved3,                    { reserved }
                      dwSVBCaps,                      { driver specific capabilities for System->Vmem blts }
                      dwSVBCKeyCaps,                  { driver color key capabilities for System->Vmem blts }
                      dwSVBFxCaps: DWord;             { driver Fx capabilities for System->Vmem blts }
                      dwSVBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for System->Vmem blts }
                      dwVSBCaps,                      { driver specific capabilities for Vmem->System blts }
                      dwVSBCKeyCaps,                  { driver color key capabilities for Vmem->System blts }
                      dwVSBFxCaps: DWord;             { driver Fx capabilities for Vmem->System blts }
                      dwVSBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for Vmem->System blts }
                      dwSSBCaps,                      { driver specific capabilities for System->System blts }
                      dwSSBCKeyCaps,                  { driver color key capabilities for System->System blts }
                      dwSSBFxCaps: DWord;             { driver Fx capabilities for System->System blts }
                      dwSSBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for System->System blts }
                      dwReserved4,
                      dwReserved5,
                      dwReserved6: DWord;
                    End;

     { This structure is the TDDCaps structure as it was in version 5 of Direct X.
       It is present for back compatability. }
      PDDCaps_DX5 = ^TDDCaps_DX5;
      TDDCaps_DX5 = Packed record  { Size is 364 }
                      dwSize,                                { size of the DDDRIVERCaps structure }
                      dwCaps,                                { driver specific capabilities }
                      dwCaps2,                               { more driver specific capabilites }
                      dwCKeyCaps,                            { color key capabilities of the surface }
                      dwFxCaps,                              { driver specific stretching and effects capabilites }
                      dwFxAlphaCaps,                         { alpha driver specific capabilities }
                      dwPalCaps,                             { palette capabilities }
                      dwSVCaps,                              { stereo vision capabilities }
                      dwAlphaBltConstBitDepths,              { DDBD_2,4,8 }
                      dwAlphaBltPixelBitDepths,              { DDBD_1,2,4,8 }
                      dwAlphaBltSurfaceBitDepths,            { DDBD_1,2,4,8 }
                      dwAlphaOverlayConstBitDepths,          { DDBD_2,4,8 }
                      dwAlphaOverlayPixelBitDepths,          { DDBD_1,2,4,8 }
                      dwAlphaOverlaySurfaceBitDepths,        { DDBD_1,2,4,8 }
                      dwZBufferBitDepths,                    { DDBD_8,16,24,32 }
                      dwVidMemTotal,                         { total amount of video memory }
                      dwVidMemFree,                          { amount of free video memory }
                      dwMaxVisibleOverlays,                  { maximum number of visible overlays }
                      dwCurrVisibleOverlays,                 { current number of visible overlays }
                      dwNumFourCCCodes,                      { number of four cc codes }
                      dwAlignBoundarySrc,                    { source rectangle alignment }
                      dwAlignSizeSrc,                        { source rectangle byte size }
                      dwAlignBoundaryDest,                   { dest rectangle alignment }
                      dwAlignSizeDest,                       { dest rectangle byte size }
                      dwAlignStrideAlign: DWord;             { stride alignment }
                      dwRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported }
                      ddsCaps: TDDSCaps;                     { TDDSCaps structure has all the general capabilities }
                      dwMinOverlayStretch,                   { minimum overlay stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxOverlayStretch,                   { maximum overlay stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMinLiveVideoStretch,                 { minimum live video stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxLiveVideoStretch,                 { maximum live video stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMinHwCodecStretch,                   { minimum hardware codec stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxHwCodecStretch,                   { maximum hardware codec stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwReserved1,                           { reserved }
                      dwReserved2,                           { reserved }
                      dwReserved3,                           { reserved }
                      dwSVBCaps,                             { driver specific capabilities for System->Vmem blts }
                      dwSVBCKeyCaps,                         { driver color key capabilities for System->Vmem blts }
                      dwSVBFxCaps: DWord;                    { driver Fx capabilities for System->Vmem blts }
                      dwSVBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for System->Vmem blts }
                      dwVSBCaps,                             { driver specific capabilities for Vmem->System blts }
                      dwVSBCKeyCaps,                         { driver color key capabilities for Vmem->System blts }
                      dwVSBFxCaps: DWord;                    { driver Fx capabilities for Vmem->System blts }
                      dwVSBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for Vmem->System blts }
                      dwSSBCaps,                             { driver specific capabilities for System->System blts }
                      dwSSBCKeyCaps,                         { driver color key capabilities for System->System blts }
                      dwSSBFxCaps: DWord;                    { driver Fx capabilities for System->System blts }
                      dwSSBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for System->System blts }
                     { Members added for DX5 }
                      dwMaxVideoPorts,                       { maximum number of usable video ports }
                      dwCurrVideoPorts,                      { current number of video ports used }
                      dwSVBCaps2,                            { more driver specific capabilities for System->Vmem blts }
                      dwNLVBCaps,                            { driver specific capabilities for non-local->local vidmem blts }
                      dwNLVBCaps2,                           { more driver specific capabilities non-local->local vidmem blts }
                      dwNLVBCKeyCaps,                        { driver color key capabilities for non-local->local vidmem blts }
                      dwNLVBFxCaps: DWord;                   { driver Fx capabilities for non-local->local blts }
                      dwNLVBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for non-local->local blts }
                    End;

      PDDCaps_DX6 = ^TDDCaps_DX6;
      TDDCaps_DX6 = Packed record  { Size is 380 }
                      dwSize,                         { size of the DDDRIVERCaps structure }
                      dwCaps,                         { driver specific capabilities }
                      dwCaps2,                        { more driver specific capabilites }
                      dwCKeyCaps,                     { color key capabilities of the surface }
                      dwFxCaps,                       { driver specific stretching and effects capabilites }
                      dwFxAlphaCaps,                  { alpha driver specific capabilities }
                      dwPalCaps,                      { palette capabilities }
                      dwSVCaps,                       { stereo vision capabilities }
                      dwAlphaBltConstBitDepths,       { DDBD_2,4,8 }
                      dwAlphaBltPixelBitDepths,       { DDBD_1,2,4,8 }
                      dwAlphaBltSurfaceBitDepths,     { DDBD_1,2,4,8 }
                      dwAlphaOverlayConstBitDepths,   { DDBD_2,4,8 }
                      dwAlphaOverlayPixelBitDepths,   { DDBD_1,2,4,8 }
                      dwAlphaOverlaySurfaceBitDepths, { DDBD_1,2,4,8 }
                      dwZBufferBitDepths,             { DDBD_8,16,24,32 }
                      dwVidMemTotal,                  { total amount of video memory }
                      dwVidMemFree,                   { amount of free video memory }
                      dwMaxVisibleOverlays,           { maximum number of visible overlays }
                      dwCurrVisibleOverlays,          { current number of visible overlays }
                      dwNumFourCCCodes,               { number of four cc codes }
                      dwAlignBoundarySrc,             { source rectangle alignment }
                      dwAlignSizeSrc,                 { source rectangle byte size }
                      dwAlignBoundaryDest,            { dest rectangle alignment }
                      dwAlignSizeDest,                { dest rectangle byte size }
                      dwAlignStrideAlign: DWord;      { stride alignment }
                      dwRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported }
                      ddsOldCaps: TDDSCaps;           { Was dssCaps: TDDSCaps. ddsCaps is of type TDDScaps2 for DX6  }
                      dwMinOverlayStretch,            { minimum overlay stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxOverlayStretch,            { maximum overlay stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMinLiveVideoStretch,          { minimum live video stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxLiveVideoStretch,          { maximum live video stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMinHwCodecStretch,            { minimum hardware codec stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwMaxHwCodecStretch,            { maximum hardware codec stretch factor multiplied by 1000, eg 1000 == 1.0, 1300 == 1.3 }
                      dwReserved1,                    { reserved }
                      dwReserved2,                    { reserved }
                      dwReserved3,                    { reserved }
                      dwSVBCaps,                      { driver specific capabilities for System->Vmem blts }
                      dwSVBCKeyCaps,                  { driver color key capabilities for System->Vmem blts }
                      dwSVBFxCaps: DWord;             { driver Fx capabilities for System->Vmem blts }
                      dwSVBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for System->Vmem blts }
                      dwVSBCaps,                      { driver specific capabilities for Vmem->System blts }
                      dwVSBCKeyCaps,                  { driver color key capabilities for Vmem->System blts }
                      dwVSBFxCaps: DWord;             { driver Fx capabilities for Vmem->System blts }
                      dwVSBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for Vmem->System blts }
                      dwSSBCaps,                      { driver specific capabilities for System->System blts }
                      dwSSBCKeyCaps,                  { driver color key capabilities for System->System blts }
                      dwSSBFxCaps: DWord;             { driver Fx capabilities for System->System blts }
                      dwSSBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for System->System blts }
                     { Members added for DX5 }
                      dwMaxVideoPorts,                { maximum number of usable video ports }
                      dwCurrVideoPorts,               { current number of video ports used }
                      dwSVBCaps2,                     { more driver specific capabilities for System->Vmem blts }
                      dwNLVBCaps,                     { driver specific capabilities for non-local->local vidmem blts }
                      dwNLVBCaps2,                    { more driver specific capabilities non-local->local vidmem blts }
                      dwNLVBCKeyCaps,                 { driver color key capabilities for non-local->local vidmem blts }
                      dwNLVBFxCaps: DWord;            { driver Fx capabilities for non-local->local blts }
                      dwNLVBRops: packed array [ 0 .. DD_ROP_Space-1 ] of DWord; { ROPS supported for non-local->local blts }
                     { Members added for DX6 release }
                      ddsCaps: TDDSCaps2;             { Surface Caps }
                    End;

      TDDCaps_DX7 = TDDCaps_DX6;
      PDDCaps = ^TDDCaps;
     {$IfDef DirectX3}
      TDDCaps = TDDCaps_DX3;
     {$Else}
     {$IfDef DirectX5}
      TDDCaps = TDDCaps_DX5;
     {$Else}
     {$IfDef DirectX6}
      TDDCaps = TDDCaps_DX6;
     {$Else}
      TDDCaps = TDDCaps_DX7;
     {$EndIf} {DirectX6}
     {$EndIf} {DirectX5}
     {$EndIf} {DirectX3}

     { TDDPixelFormat }
      PDDPixelFormat_DX5 = ^TDDPixelFormat_DX5;
      TDDPixelFormat_DX5 = Packed record  { Size is 32 }
                             dwSize,          { size of structure }
                             dwFlags,         { pixel format flags }
                             dwFourCC: DWord; { (FourCC code) }
                             Case Integer of
                               0:( dwZBufferBitDepth: DWord ); { how many bits for z buffers }
                               1:( dwAlphaBitDepth: DWord );   { how many bits for alpha channels }
                               2:( dwRGBBitCount,              { how many bits per pixel }
                                   dwRBitMask,                 { mask for red bit }
                                   dwGBitMask,                 { mask for green bits }
                                   dwBBitMask,                 { mask for blue bits }
                                   dwRGBAlphaBitMask: DWord ); { mask for alpha channel }
                               3:( dwYUVBitCount,              { how many bits per pixel }
                                   dwYBitMask,                 { mask for Y bits }
                                   dwUBitMask,                 { mask for U bits }
                                   dwVBitMask: DWord;          { mask for V bits }
                                   Case Integer of
                                     0:( dwYUVAlphaBitMask: DWord ); { mask for alpha channel }
                                     1:( dwRGBZBitMask: DWord );
                                     2:( dwYUVZBitMask: DWord ) );
                           End;
      PDDPixelFormat_DX6 = ^TDDPixelFormat_DX6;
      TDDPixelFormat_DX6 = Packed record  { Size is 32 }
                             dwSize,          { size of structure }
                             dwFlags,         { pixel format flags }
                             dwFourCC: DWord; { (FourCC code) }
                             Case Integer of
                               1:( dwRGBBitCount,              { how many bits per pixel }
                                   dwRBitMask,                 { mask for red bit }
                                   dwGBitMask,                 { mask for green bits }
                                   dwBBitMask,                 { mask for blue bits }
                                   dwRGBAlphaBitMask: DWord ); { mask for alpha channel }
                               2:( dwYUVBitCount,              { how many bits per pixel }
                                   dwYBitMask,                 { mask for Y bits }
                                   dwUBitMask,                 { mask for U bits }
                                   dwVBitMask,                 { mask for V bits }
                                   dwYUVAlphaBitMask: DWord ); { mask for alpha channel }
                               3:( dwZBufferBitDepth,                { how many total bits/pixel in z buffer (including any stencil bits) }
                                   dwStencilBitDepth,                { how many stencil bits (note: dwZBufferBitDepth-dwStencilBitDepth is total Z-only bits) }
                                   dwZBitMask,                       { mask for Z bits }
                                   dwStencilBitMask,                 { mask for stencil bits }
                                   dwLuminanceAlphaBitMask: DWord ); { mask for alpha channel }
                               4:( dwAlphaBitDepth,         { how many bits for alpha channels }
                                   dwLuminanceBitMask,      { mask for luminance bits }
                                   dwBumpDvBitMask,         { mask for bump map V delta bits }
                                   dwBumpLuminanceBitMask,  { mask for luminance in bump map }
                                   dwRGBZBitMask: DWord );  { mask for Z channel }
                               5:( dwLuminanceBitCount,     { how many bits per pixel }
                                   dwBumpDuBitMask,         { mask for bump map U delta bits }
                                   Fill1,
                                   Fill2,
                                   dwYUVZBitMask: DWord );  { mask for Z channel }
                               6:( dwBumpBitCount: DWord ); { how many bits per "buxel", total }
                           End;
      TDDPixelFormat_DX3 = TDDPixelFormat_DX5;
      TDDPixelFormat_DX7 = TDDPixelFormat_DX6;
      PDDPixelFormat = ^TDDPixelFormat;
     {$IfDef DirectX3}
      TDDPixelFormat = TDDPixelFormat_DX3;
     {$Else}
     {$IfDef DirectX5}
      TDDPixelFormat = TDDPixelFormat_DX5;
     {$Else}
     {$IfDef DirectX6}
      TDDPixelFormat = TDDPixelFormat_DX6;
     {$Else}
      TDDPixelFormat = TDDPixelFormat_DX7;
     {$EndIf} {DirectX6}
     {$EndIf} {DirectX5}
     {$EndIf} {DirectX3}

     { TDDOverlayFx }
      PDDOverlayFx = ^TDDOverlayFx;
      TDDOverlayFx = Packed record  { Size is 56/72 }
                       dwSize,                               { size of structure }
                       dwAlphaEdgeBlendBitDepth,             { Bit depth used to specify constant for alpha edge blend }
                       dwAlphaEdgeBlend,                     { Constant to use as alpha for edge blend }
                       dwReserved,
                       dwAlphaDestConstBitDepth: DWord;      { Bit depth used to specify alpha constant for destination }
                       Case Integer of
                         0:( dwAlphaDestConst,               { Constant to use as alpha channel for dest }
                             dwAlphaSrcConstBitDepth,        { Bit depth used to specify alpha constant for source }
                             dwAlphaSrcConst: DWord;         { Constant to use as alpha channel for src }
                             dckDestColorkey,                { DestColorkey override }
                             dckSrcColorkey: TDDColorKey;    { DestColorkey override }
                             dwDDFx,                         { Overlay Fx }
                             dwFlags: DWord );               { flags }
                         1:( lpDDSAlphaDest: PDirectDrawSurface;  { Surface to use as alpha channel for dest }
                             filler: DWord;
                             lpDDSAlphaSrc: PDirectDrawSurface ); { Surface to use as alpha channel for src }
                     End;

     { TDDBltBatch: BltBatch entry structure }
      PDDBltBatch = ^TDDBltBatch;
      TDDBltBatch = Packed record  { Size is 20/40 }
                      lpRDest: PRect;
                      lpDDSSrc: IDirectDrawSurface;
                      lpRSrc: PRect;
                      dwFlags: DWord;
                     {$IfDef Windows64}
                      Filler: DWord;
                     {$EndIf}
                      lpDDBltFx: PDDBltFx;
                    End;

     { TDDGammaRamp }
      PDDGammaRamp = ^TDDGammaRamp;
      TDDGammaRamp = Packed record  { Size is 1536 }
                       Red,
                       Green,
                       Blue: packed array [ 0 .. 255 ] of Word;
                     End;

     { This is the structure within which DirectDraw returns data about the current graphics driver and chipset }
      PDDDeviceIdentifier = ^TDDDeviceIdentifier;
      TDDDeviceIdentifier = packed Record  { Size is 1064 }
     { These elements are for presentation to the user only. They should not be used to identify particular
       drivers, since this is unreliable and many different strings may be associated with the same
       device, and the same driver from different vendors. }
                              szDriver,
                              szDescription: packed array[ 0 .. Max_DDDeviceID_String-1 ] of Char;
     { This element is the version of the DirectDraw/3D driver. It is legal to do <, > comparisons
       on the whole 64 bits. Caution should be exercised if you use this element to identify problematic
       drivers. It is recommended that guidDeviceIdentifier is used for this purpose. }
     { This version has the form:
         wProduct = HIWORD(liDriverVersion.HighPart)
         wVersion = LOWORD(liDriverVersion.HighPart)
         wSubVersion = HIWORD(liDriverVersion.LowPart)
         wBuild = LOWORD(liDriverVersion.LowPart) }
                              liDriverVersion: TLargeInteger; { Defined for applications and other 32 bit components }
     { These elements can be used to identify particular chipsets. Use with extreme caution.
         dwVendorId     Identifies the manufacturer. May be zero if unknown.
         dwDeviceId     Identifies the type of chipset. May be zero if unknown.
         dwSubSysId     Identifies the subsystem, typically this means the particular board. May be zero if unknown.
         dwRevision     Identifies the revision level of the chipset. May be zero if unknown. }
                              dwVendorId,
                              dwDeviceId,
                              dwSubSysId,
                              dwRevision: DWord;
     { This element can be used to check changes in driver/chipset. This GUID is a unique identifier for the
       driver/chipset pair. Use this element if you wish to track changes to the driver/chipset in order to
       reprofile the graphics subsystem.
       This element can also be used to identify particular problematic drivers. }
                              guidDeviceIdentifier: TGUID;
                            End;

      PDDDeviceIdentifier2 = ^TDDDeviceIdentifier2;
      TDDDeviceIdentifier2 = Packed record  { Size is 1072 }
     { These elements are for presentation to the user only. They should not be used to identify particular
       drivers, since this is unreliable and many different strings may be associated with the same
       device, and the same driver from different vendors. }
                               szDriver,
                               szDescription: packed array[ 0 .. Max_DDDeviceID_String-1 ] of Char;
     { This element is the version of the DirectDraw/3D driver. It is legal to do <, > comparisons
       on the whole 64 bits. Caution should be exercised if you use this element to identify problematic
       drivers. It is recommended that guidDeviceIdentifier is used for this purpose. }
     { This version has the form:
         wProduct = HIWORD(liDriverVersion.HighPart)
         wVersion = LOWORD(liDriverVersion.HighPart)
         wSubVersion = HIWORD(liDriverVersion.LowPart)
         wBuild = LOWORD(liDriverVersion.LowPart) }
                               liDriverVersion: TLargeInteger; { Defined for applications and other 32 bit components }
     { These elements can be used to identify particular chipsets. Use with extreme caution.
         dwVendorId     Identifies the manufacturer. May be zero if unknown.
         dwDeviceId     Identifies the type of chipset. May be zero if unknown.
         dwSubSysId     Identifies the subsystem, typically this means the particular board. May be zero if unknown.
         dwRevision     Identifies the revision level of the chipset. May be zero if unknown. }
                               dwVendorId,
                               dwDeviceId,
                               dwSubSysId,
                               dwRevision: DWord;
     { This element can be used to check changes in driver/chipset. This GUID is a unique identifier for the
       driver/chipset pair. Use this element if you wish to track changes to the driver/chipset in order to
       reprofile the graphics subsystem.
       This element can also be used to identify particular problematic drivers. }
                               guidDeviceIdentifier: TGUID;
     { This element is used to determine the Windows Hardware Quality Lab (WHQL)
       certification level for this driver/device pair. }
                               dwWHQLLevel: DWord;
                               Filler: DWord;
                             End;

     { callbacks }
     {$IfDef SpeedPascal}
      TClipperCallback = Function( lpDDClipper: IDirectDrawClipper; My_hWnd: HWnd; Code: DWord; lpContext: Pointer): HResult; APIEntry;
      TSurfacesStreamingCallback = Function( Arg: DWord ): HResult; APIEntry;
     {$Else}
     {$IfDef VirtualPascal}
     {&StdCall+}
      TClipperCallback = Function( lpDDClipper: IDirectDrawClipper; My_hWnd: HWnd; Code: DWord; lpContext: Pointer): HResult;
      TSurfacesStreamingCallback = Function( Arg: DWord ): HResult;
     {&StdCall-}
     {$Else}
     {$IfDef FreePascal}
      TClipperCallback = Function( lpDDClipper: IDirectDrawClipper; My_hWnd: HWnd; Code: DWord; lpContext: Pointer): HResult; StdCall;
      TSurfacesStreamingCallback = Function( Arg: DWord ): HResult; StdCall;
     {$Else}
     {$IfDef Delphi}
      TClipperCallback = Function( lpDDClipper: IDirectDrawClipper; My_hWnd: HWnd; Code: DWord; lpContext: Pointer): HResult; StdCall;
      TSurfacesStreamingCallback = Function( Arg: DWord ): HResult; StdCall;
     {$Else}
      Not yet implemented.
     {$EndIf} {D}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}

     { TDDSurfaceDesc }
      PDDSurfaceDesc_DX5 = ^TDDSurfaceDesc_DX5;
      TDDSurfaceDesc_DX5 = Packed record  { Size is 108 / 120 }
                             dwSize,          { size of the TDDSurfaceDesc structure }
                             dwFlags,         { determines what fields are valid }
                             dwHeight,        { height of surface to be created }
                             dwWidth: DWord;  { width of input surface }
                            {$IfDef SpeedPascal}
                             lPitch: LongInt; { distance to start of next line (return value only) }
                            { dwLinearSize: DWord absolute IPitch;} { unused at the moment }
                             dwBackBufferCount: DWord; { number of back buffers requested }
                             Case Integer of
                               0:( dwZBufferBitDepth: DWord );          { depth of Z buffer requested }
                               1:( dwRefreshRate: DWord );              { refresh rate (used when display mode is described) }
                               2:( dwMipMapCount,                       { number of mip-map levels requested }
                                   dwAlphaBitDepth,                     { depth of alpha buffer requested }
                                   dwReserved: DWord;
                                  {$IfDef Windows64}
                                   Filler: DWord;
                                  {$EndIf}
                                   lpSurface: Pointer;                  { Pointer to the associated surface memory }
                                   ddckCKDestOverlay,                   { color key for destination overlay use }
                                   ddckCKDestBlt,                       { color key for destination blt use }
                                   ddckCKSrcOverlay,                    { color key for source overlay use }
                                   ddckCKSrcBlt: TDDColorKey;           { color key for source blt use }
                                   ddpfPixelFormat: TDDPixelFormat_DX5; { pixel format description of the surface }
                                   ddsCaps: TDDSCaps                    { direct draw surface capabilities }
                                  {$IfDef Windows64}
                                   ;Filler2: DWord
                                  {$EndIf}
                                   );
                            {$Else}
                             Case Integer of
                               0:( dwLinearSize: DWord );   { unused at the moment }
                               1:( lPitch: LongInt;          { distance to start of next line (return value only) }
                                   dwBackBufferCount: DWord; { number of back buffers requested }
                                   Case Integer of
                                     0:( dwZBufferBitDepth: DWord );          { depth of Z buffer requested }
                                     1:( dwRefreshRate: DWord );              { refresh rate (used when display mode is described) }
                                     2:( dwMipMapCount,                       { number of mip-map levels requested }
                                         dwAlphaBitDepth,                     { depth of alpha buffer requested }
                                         dwReserved: DWord;
                                        {$IfDef Windows64}
                                         Filler: DWord;
                                        {$EndIf}
                                         lpSurface: Pointer;                  { Pointer to the associated surface memory }
                                         ddckCKDestOverlay,                   { color key for destination overlay use }
                                         ddckCKDestBlt,                       { color key for destination blt use }
                                         ddckCKSrcOverlay,                    { color key for source overlay use }
                                         ddckCKSrcBlt: TDDColorKey;           { color key for source blt use }
                                         ddpfPixelFormat: TDDPixelFormat_DX5; { pixel format description of the surface }
                                         ddsCaps: TDDSCaps                    { direct draw surface capabilities }
                                        {$IfDef Windows64}
                                         ;Filler2: DWord
                                        {$EndIf}
                                         ) );
                            {$EndIf} {SP}
                           End;

      PDDSurfaceDesc_DX6 = ^TDDSurfaceDesc_DX6;
      TDDSurfaceDesc_DX6 = Packed record  { Size is 108 / 120 }
                             dwSize,          { size of the TDDSurfaceDesc structure }
                             dwFlags,         { determines what fields are valid }
                             dwHeight,        { height of surface to be created }
                             dwWidth: DWord;  { width of input surface }
                            {$IfDef SpeedPascal}
                             lPitch: LongInt; { distance to start of next line (return value only) }
                            { dwLinearSize: DWord absolute IPitch;} { unused at the moment }
                             dwBackBufferCount: DWord; { number of back buffers requested }
                             Case Integer of
                               0:( dwMipMapCount,                       { number of mip-map levels requested }
                                   dwAlphaBitDepth,                     { depth of alpha buffer requested }
                                   dwReserved: DWord;
                                  {$IfDef Windows64}
                                   Filler: DWord;
                                  {$EndIf}
                                   lpSurface: Pointer;                  { Pointer to the associated surface memory }
                                   ddckCKDestOverlay,                   { color key for destination overlay use }
                                   ddckCKDestBlt,                       { color key for destination blt use }
                                   ddckCKSrcOverlay,                    { color key for source overlay use }
                                   ddckCKSrcBlt: TDDColorKey;           { color key for source blt use }
                                   ddpfPixelFormat: TDDPixelFormat_DX6; { pixel format description of the surface }
                                   ddsCaps: TDDSCaps                    { direct draw surface capabilities }
                                  {$IfDef Windows64}
                                   ;Filler2: DWord
                                  {$EndIf}
                                   );
                               1:( dwZBufferBitDepth: DWord );          { depth of Z buffer requested }
                               2:( dwRefreshRate: DWord );              { refresh rate (used when display mode is described) }
                            {$Else}
                             Case Integer of
                               0:( dwLinearSize: DWord );       { unused at the moment }
                               1:( lPitch: LongInt;              { distance to start of next line (return value only) }
                                   dwBackBufferCount: DWord;     { number of back buffers requested }
                                   Case Integer of
                                     0:( dwMipMapCount,                       { number of mip-map levels requested }
                                         dwAlphaBitDepth,                     { depth of alpha buffer requested }
                                         dwReserved: DWord;
                                        {$IfDef Windows64}
                                         Filler: DWord;
                                        {$EndIf}
                                         lpSurface: Pointer;                  { Pointer to the associated surface memory }
                                         ddckCKDestOverlay,                   { color key for destination overlay use }
                                         ddckCKDestBlt,                       { color key for destination blt use }
                                         ddckCKSrcOverlay,                    { color key for source overlay use }
                                         ddckCKSrcBlt: TDDColorKey;           { color key for source blt use }
                                         ddpfPixelFormat: TDDPixelFormat_DX6; { pixel format description of the surface }
                                         ddsCaps: TDDSCaps                    { direct draw surface capabilities }
                                        {$IfDef Windows64}
                                         ;Filler2: DWord
                                        {$EndIf}
                                          );
                                     1:( dwZBufferBitDepth: DWord );          { depth of Z buffer requested }
                                     2:( dwRefreshRate: DWord ) );            { refresh rate (used when display mode is described) }
                            {$EndIf} {SP}
                           End;
      PDDSurfaceDesc = ^TDDSurfaceDesc;
     {$IfDef DirectX5}
      TDDSurfaceDesc = TDDSurfaceDesc_DX5;
     {$Else}
      TDDSurfaceDesc = TDDSurfaceDesc_DX6;
     {$EndIf}

     { TDDSurfaceDesc2 }
      PDDSurfaceDesc2 = ^TDDSurfaceDesc2;
      TDDSurfaceDesc2 = packed Record  { Size is 124/136 }
                          dwSize,                   { size of the TDDSurfaceDesc structure }
                          dwFlags,                  { determines what fields are valid }
                          dwHeight,                 { height of surface to be created }
                          dwWidth: DWord;           { width of input surface }
                         {$IfDef SpeedPascal}
                          lPitch: LongInt;          { distance to start of next line (return value only) }
                         { dwLinearSize: DWord absolute IPitch;} { Formless late-allocated optimized surface size }
                          dwBackBufferCount: DWord; { number of back buffers requested }
                          Case Integer of
                            0:( dwRefreshRate: DWord );          { refresh rate (used when display mode is described) }
                            1:( dwMipMapCount,                   { number of mip-map levels requested }
                                dwAlphaBitDepth,                 { depth of alpha buffer requested }
                                dwReserved: DWord;
                               {$IfDef Windows64}
                                Filler3: DWord;
                               {$EndIf}
                                lpSurface: Pointer;              { Pointer to the associated surface memory }
                                ddckCKDestOverlay,               { color key for destination overlay use }
                                ddckCKDestBlt,                   { color key for destination blt use }
                                ddckCKSrcOverlay,                { color key for source overlay use }
                                ddckCKSrcBlt: TDDColorKey;       { color key for source blt use }
                                ddpfPixelFormat: TDDPixelFormat; { pixel format description of the surface }
                                ddsCaps: TDDSCaps2;              { direct draw surface capabilities }
                                dwTextureStage: DWord            { stage in multitexture cascade }
                               {$IfDef Windows64}
                                ; Filler4: DWord
                               {$EndIf}
                              );
                         {$Else}
                          Case Integer of
                            0:( lPitch: LongInt );        { distance to start of next line (return value only) }
                            1:( dwLinearSize: DWord;      { Formless late-allocated optimized surface size }
                                dwBackBufferCount: DWord; { number of back buffers requested }
                                Case Integer of
                                  0:( dwRefreshRate: DWord );          { refresh rate (used when display mode is described) }
                                  1:( dwMipMapCount,                   { number of mip-map levels requested }
                                      dwAlphaBitDepth,                 { depth of alpha buffer requested }
                                      dwReserved: DWord;
                                     {$IfDef Windows64}
                                      Filler3: DWord;
                                     {$EndIf}
                                      lpSurface: Pointer;              { Pointer to the associated surface memory }
                                      ddckCKDestOverlay,               { color key for destination overlay use }
                                      ddckCKDestBlt,                   { color key for destination blt use }
                                      ddckCKSrcOverlay,                { color key for source overlay use }
                                      ddckCKSrcBlt: TDDColorKey;       { color key for source blt use }
                                      ddpfPixelFormat: TDDPixelFormat; { pixel format description of the surface }
                                      ddsCaps: TDDSCaps2;              { direct draw surface capabilities }
                                      dwTextureStage: DWord            { stage in multitexture cascade }
                                     {$IfDef Windows64}
                                      ; Filler4: DWord
                                     {$EndIf}
                                    ) );
                         {$EndIf} {SP}
                        End;

     { TDDOptSurfaceDesc }
      PDDOptSurfaceDesc = ^TDDOptSurfaceDesc;
      TDDOptSurfaceDesc = packed Record  { Size is 48 }
                            dwSize,                    { size of the DDOPTSurfaceDESC structure }
                            dwFlags: DWord;            { determines what fields are valid }
                            ddSCaps: TDDSCaps2;        { Common caps like: Memory type }
                            ddOSCaps: TDDOSCaps;       { Common caps like: Memory type }
                            guid: TGUID;               { Compression technique GUID }
                            dwCompressionRatio: DWord; { Compression ratio }
                          End;

     { DDColorControl }
      PDDColorControl = ^TDDColorControl;
      TDDColorControl = packed Record  { Size is 40 }
                          dwSize,
                          dwFlags: DWord;
                          lBrightness,
                          lContrast,
                          lHue,
                          lSaturation,
                          lSharpness,
                          lGamma,
                          lColorEnable: LongInt;
                          dwReserved1: DWord;
                        End;
     { callbacks }
     {$IfNDef WinNT}
     {$IfDef SpeedPascal}
      TDDEnumModesCallback = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult; APIEntry;
      TDDEnumModesCallback2 = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; APIEntry;
      TDDEnumSurfacesCallback = Function( lpDDSurface: IDirectDrawSurface; Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult; APIEntry;
      TDDEnumSurfacesCallback2 = Function( lpDDSurface: IDirectDrawSurface4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; APIEntry;
      TDDEnumSurfacesCallback7 = Function( lpDDSurface: IDirectDrawSurface7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; APIEntry;
     {$Else}
     {$IfDef VirtualPascal}
     {&StdCall+}
      TDDEnumModesCallback = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult;
      TDDEnumModesCallback2 = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult;
      TDDEnumSurfacesCallback = Function( lpDDSurface: IDirectDrawSurface; Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult;
      TDDEnumSurfacesCallback2 = Function( lpDDSurface: IDirectDrawSurface4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult;
      TDDEnumSurfacesCallback7 = Function( lpDDSurface: IDirectDrawSurface7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult;
     {&StdCall-}
     {$Else}
     {$IfDef FreePascal}
      TDDEnumModesCallback = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult; StdCall;
      TDDEnumModesCallback2 = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; StdCall;
      TDDEnumSurfacesCallback = Function( lpDDSurface: IDirectDrawSurface; Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult; StdCall;
      TDDEnumSurfacesCallback2 = Function( lpDDSurface: IDirectDrawSurface4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; StdCall;
      TDDEnumSurfacesCallback7 = Function( lpDDSurface: IDirectDrawSurface7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; StdCall;
     {$Else}
     {$IfDef Delphi}
      TDDEnumModesCallback = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult; StdCall;
      TDDEnumModesCallback2 = Function( Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; StdCall;
      TDDEnumSurfacesCallback = Function( lpDDSurface: IDirectDrawSurface; Const lpDDSurfaceDesc: TDDSurfaceDesc; lpContext: Pointer ): HResult; StdCall;
      TDDEnumSurfacesCallback2 = Function( lpDDSurface: IDirectDrawSurface4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; StdCall;
      TDDEnumSurfacesCallback7 = Function( lpDDSurface: IDirectDrawSurface7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; lpContext: Pointer ): HResult; StdCall;
     {$Else}
      Not yet implemented.
     {$EndIf} {D}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}
     {$EndIf} {WinNT}
     { INTERACES FOLLOW:
        IDirectDraw
        IDirectDrawClipper
        IDirectDrawPalette
        IDirectDrawSurface }

     { IDirectDraw }
      IDirectDraw_Interface = ^IDirectDraw_Structure;
      IDirectDraw_Structure = packed Record
                               { IDirectDraw methods }
                               {$IfDef SpeedPascal}
                                QueryInterface: Function( idd: IDirectDraw; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                AddRef: Function( idd: IDirectDraw ): LongInt; APIEntry;
                                Release: Function( idd: IDirectDraw ): LongInt; APIEntry;
                                Compact: Function( idd: IDirectDraw ): HResult; APIEntry;
                                CreateClipper: Function( idd: IDirectDraw; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; APIEntry;
                                CreatePalette: Function( idd: IDirectDraw; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; APIEntry;
                                CreateSurface: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult; APIEntry;
                                DuplicateSurface: Function( idd: IDirectDraw; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult; APIEntry;
                                EnumDisplayModes: Function( idd: IDirectDraw; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult; APIEntry;
                                EnumSurfaces: Function( idd: IDirectDraw; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                FlipToGDISurface: Function( idd :IDirectDraw ): HResult; APIEntry;
                                GetCaps: Function( idd: IDirectDraw; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; APIEntry;
                                GetDisplayMode: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                GetFourCCCodes: Function( idd: IDirectDraw; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; APIEntry;
                                GetGDISurface: Function( idd: IDirectDraw; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult; APIEntry;
                                GetMonitorFrequency: Function( idd: IDirectDraw; Var lpdwFrequency: DWord ): HResult; APIEntry;
                                GetScanLine: Function( idd: IDirectDraw; Var lpdwScanLine: DWord ): HResult; APIEntry;
                                GetVerticalBlankStatus: Function( idd: IDirectDraw; Var lpbIsInVB: BOOL ): HResult; APIEntry;
                                Initialize: Function( idd: IDirectDraw; lpGUID: PGUID ): HResult; APIEntry;
                                RestoreDisplayMode: Function( idd: IDirectDraw ): HResult; APIEntry;
                                SetCooperativeLevel: Function( idd: IDirectDraw; My_hWnd: HWnd; dwFlags: DWord ): HResult; APIEntry;
                                SetDisplayMode: Function( idd: IDirectDraw; dwWidth, dwHeight, dwBpp: DWord ): HResult; APIEntry;
                                WaitForVerticalBlank: Function( idd: IDirectDraw; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                               {$Else}
                               {$IfDef VirtualPascal}
                               {&StdCall+}
                                QueryInterface: Function( idd: IDirectDraw; const IID: TGUID; Var obj ): HResult;
                                AddRef: Function( idd: IDirectDraw ): LongInt;
                                Release: Function( idd: IDirectDraw ): LongInt;
                                Compact: Function( idd: IDirectDraw ): HResult;
                                CreateClipper: Function( idd: IDirectDraw; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult;
                                CreatePalette: Function( idd: IDirectDraw; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult;
                                CreateSurface: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult;
                                DuplicateSurface: Function( idd: IDirectDraw; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult;
                                EnumDisplayModes: Function( idd: IDirectDraw; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult;
                                EnumSurfaces: Function( idd: IDirectDraw; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult;
                                FlipToGDISurface: Function( idd :IDirectDraw ): HResult;
                                GetCaps: Function( idd: IDirectDraw; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult;
                                GetDisplayMode: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                GetFourCCCodes: Function( idd: IDirectDraw; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult;
                                GetGDISurface: Function( idd: IDirectDraw; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult;
                                GetMonitorFrequency: Function( idd: IDirectDraw; Var lpdwFrequency: DWord ): HResult;
                                GetScanLine: Function( idd: IDirectDraw; Var lpdwScanLine: DWord ): HResult;
                                GetVerticalBlankStatus: Function( idd: IDirectDraw; Var lpbIsInVB: BOOL ): HResult;
                                Initialize: Function( idd: IDirectDraw; lpGUID: PGUID ): HResult;
                                RestoreDisplayMode: Function( idd: IDirectDraw ): HResult;
                                SetCooperativeLevel: Function( idd: IDirectDraw; My_hWnd: HWnd; dwFlags: DWord ): HResult;
                                SetDisplayMode: Function( idd: IDirectDraw; dwWidth, dwHeight, dwBpp: DWord ): HResult;
                                WaitForVerticalBlank: Function( idd: IDirectDraw; dwFlags: DWord; hEvent: THandle ): HResult;
                               {&StdCall-}
                               {$Else}
                               {$IfDef FreePascal}
                                QueryInterface: Function( idd: IDirectDraw; Const IID: TGUID; Var obj ): HResult; StdCall;
                                AddRef: Function( idd: IDirectDraw ): LongInt; StdCall;
                                Release: Function( idd: IDirectDraw ): LongInt; StdCall;
                                Compact: Function( idd: IDirectDraw ): HResult; StdCall;
                                CreateClipper: Function( idd: IDirectDraw; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                CreatePalette: Function( idd: IDirectDraw; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                CreateSurface: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult; StdCall;
                                DuplicateSurface: Function( idd: IDirectDraw; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult; StdCall;
                                EnumDisplayModes: Function( idd: IDirectDraw; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult; StdCall;
                                EnumSurfaces: Function( idd: IDirectDraw; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                FlipToGDISurface: Function( idd :IDirectDraw ): HResult; StdCall;
                                GetCaps: Function( idd: IDirectDraw; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                GetDisplayMode: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                GetFourCCCodes: Function( idd: IDirectDraw; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                GetGDISurface: Function( idd: IDirectDraw; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult; StdCall;
                                GetMonitorFrequency: Function( idd: IDirectDraw; Var lpdwFrequency: DWord ): HResult; StdCall;
                                GetScanLine: Function( idd: IDirectDraw; Var lpdwScanLine: DWord ): HResult; StdCall;
                                GetVerticalBlankStatus: Function( idd: IDirectDraw; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                Initialize: Function( idd: IDirectDraw; lpGUID: PGUID ): HResult; StdCall;
                                RestoreDisplayMode: Function( idd: IDirectDraw ): HResult; StdCall;
                                SetCooperativeLevel: Function( idd: IDirectDraw; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                SetDisplayMode: Function( idd: IDirectDraw; dwWidth, dwHeight, dwBpp: DWord ): HResult; StdCall;
                                WaitForVerticalBlank: Function( idd: IDirectDraw; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                               {$Else}
                               {$IfDef Delphi}
                                QueryInterface: Function( idd: IDirectDraw; Const IID: TGUID; Var obj ): HResult; StdCall;
                                AddRef: Function( idd: IDirectDraw ): LongInt; StdCall;
                                Release: Function( idd: IDirectDraw ): LongInt; StdCall;
                                Compact: Function( idd: IDirectDraw ): HResult; StdCall;
                                CreateClipper: Function( idd: IDirectDraw; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                CreatePalette: Function( idd: IDirectDraw; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                CreateSurface: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult; StdCall;
                                DuplicateSurface: Function( idd: IDirectDraw; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult; StdCall;
                                EnumDisplayModes: Function( idd: IDirectDraw; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult; StdCall;
                                EnumSurfaces: Function( idd: IDirectDraw; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                FlipToGDISurface: Function( idd :IDirectDraw ): HResult; StdCall;
                                GetCaps: Function( idd: IDirectDraw; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                GetDisplayMode: Function( idd: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                GetFourCCCodes: Function( idd: IDirectDraw; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                GetGDISurface: Function( idd: IDirectDraw; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult; StdCall;
                                GetMonitorFrequency: Function( idd: IDirectDraw; Var lpdwFrequency: DWord ): HResult; StdCall;
                                GetScanLine: Function( idd: IDirectDraw; Var lpdwScanLine: DWord ): HResult; StdCall;
                                GetVerticalBlankStatus: Function( idd: IDirectDraw; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                Initialize: Function( idd: IDirectDraw; lpGUID: PGUID ): HResult; StdCall;
                                RestoreDisplayMode: Function( idd: IDirectDraw ): HResult; StdCall;
                                SetCooperativeLevel: Function( idd: IDirectDraw; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                SetDisplayMode: Function( idd: IDirectDraw; dwWidth, dwHeight, dwBpp: DWord ): HResult; StdCall;
                                WaitForVerticalBlank: Function( idd: IDirectDraw; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                               {$Else}
                                Not yet implemented.
                               {$EndIf} {D}
                               {$EndIf} {FP}
                               {$EndIf} {VP}
                               {$EndIf} {SP}
                              End;
      IDirectDraw2_Interface = ^IDirectDraw2_Structure;
      IDirectDraw2_Structure = packed Record
                                { IDirectDraw2 methods }
                                {$IfDef SpeedPascal}
                                 QueryInterface: Function( idd: IDirectDraw2; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                 AddRef: Function( idd: IDirectDraw2 ): LongInt; APIEntry;
                                 Release: Function( idd: IDirectDraw2 ): LongInt; APIEntry;
                                 Compact: Function( idd: IDirectDraw2 ): HResult; APIEntry;
                                 CreateClipper: Function( idd: IDirectDraw2; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 CreatePalette: Function( idd: IDirectDraw2; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 CreateSurface: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 DuplicateSurface: Function( idd: IDirectDraw2; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult; APIEntry;
                                 EnumDisplayModes: Function( idd: IDirectDraw2; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult; APIEntry;
                                 EnumSurfaces: Function( idd: IDirectDraw2; dwFlags: DWord; Var lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                 FlipToGDISurface: Function( idd: IDirectDraw2 ): HResult; APIEntry;
                                 GetCaps: Function( idd: IDirectDraw2; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; APIEntry;
                                 GetDisplayMode: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                 GetFourCCCodes: Function( idd: IDirectDraw2; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; APIEntry;
                                 GetGDISurface: Function( idd: IDirectDraw2; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult; APIEntry;
                                 GetMonitorFrequency: Function( idd: IDirectDraw2; Var lpdwFrequency: DWord ): HResult; APIEntry;
                                 GetScanLine: Function( idd: IDirectDraw2; Var lpdwScanLine: DWord ): HResult; APIEntry;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw2; Var lpbIsInVB: BOOL ): HResult; APIEntry;
                                 Initialize: Function( idd: IDirectDraw2; lpGUID: PGUID ): HResult; APIEntry;
                                 RestoreDisplayMode: Function( idd: IDirectDraw2 ): HResult; APIEntry;
                                 SetCooperativeLevel: Function( idd: IDirectDraw2; My_hWnd: HWnd; dwFlags: DWord ): HResult; APIEntry;
                                 SetDisplayMode: Function( idd: IDirectDraw2; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; APIEntry;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw2; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw2; Var lpDDSCaps: TDDSCaps; Var lpdwTotal, lpdwFree: DWord ): HResult; APIEntry;
                                {$Else}
                                {$IfDef VirtualPascal}
                                {&StdCall+}
                                 QueryInterface: Function( idd: IDirectDraw2; Const IID: TGUID; Var obj ): HResult;
                                 AddRef: Function( idd: IDirectDraw2 ): LongInt;
                                 Release: Function( idd: IDirectDraw2 ): LongInt;
                                 Compact: Function( idd: IDirectDraw2 ): HResult;
                                 CreateClipper: Function( idd: IDirectDraw2; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult;
                                 CreatePalette: Function( idd: IDirectDraw2; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult;
                                 CreateSurface: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult;
                                 DuplicateSurface: Function( idd: IDirectDraw2; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult;
                                 EnumDisplayModes: Function( idd: IDirectDraw2; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult;
                                 EnumSurfaces: Function( idd: IDirectDraw2; dwFlags: DWord; Var lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult;
                                 FlipToGDISurface: Function( idd: IDirectDraw2 ): HResult;
                                 GetCaps: Function( idd: IDirectDraw2; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult;
                                 GetDisplayMode: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                 GetFourCCCodes: Function( idd: IDirectDraw2; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult;
                                 GetGDISurface: Function( idd: IDirectDraw2; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult;
                                 GetMonitorFrequency: Function( idd: IDirectDraw2; Var lpdwFrequency: DWord ): HResult;
                                 GetScanLine: Function( idd: IDirectDraw2; Var lpdwScanLine: DWord ): HResult;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw2; Var lpbIsInVB: BOOL ): HResult;
                                 Initialize: Function( idd: IDirectDraw2; lpGUID: PGUID ): HResult;
                                 RestoreDisplayMode: Function( idd: IDirectDraw2 ): HResult;
                                 SetCooperativeLevel: Function( idd: IDirectDraw2; My_hWnd: HWnd; dwFlags: DWord ): HResult;
                                 SetDisplayMode: Function( idd: IDirectDraw2; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw2; dwFlags: DWord; hEvent: THandle ): HResult;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw2; Var lpDDSCaps: TDDSCaps; Var lpdwTotal, lpdwFree: DWord ): HResult;
                                {&StdCall-}
                                {$Else}
                                {$IfDef FreePascal}
                                 QueryInterface: Function( idd: IDirectDraw2; Const IID: TGUID; Var obj ): HResult; StdCall;
                                 AddRef: Function( idd: IDirectDraw2 ): LongInt; StdCall;
                                 Release: Function( idd: IDirectDraw2 ): LongInt; StdCall;
                                 Compact: Function( idd: IDirectDraw2 ): HResult; StdCall;
                                 CreateClipper: Function( idd: IDirectDraw2; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreatePalette: Function( idd: IDirectDraw2; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreateSurface: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult; StdCall;
                                 DuplicateSurface: Function( idd: IDirectDraw2; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult; StdCall;
                                 EnumDisplayModes: Function( idd: IDirectDraw2; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult; StdCall;
                                 EnumSurfaces: Function( idd: IDirectDraw2; dwFlags: DWord; Var lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                 FlipToGDISurface: Function( idd: IDirectDraw2 ): HResult; StdCall;
                                 GetCaps: Function( idd: IDirectDraw2; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                 GetDisplayMode: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                 GetFourCCCodes: Function( idd: IDirectDraw2; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                 GetGDISurface: Function( idd: IDirectDraw2; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult; StdCall;
                                 GetMonitorFrequency: Function( idd: IDirectDraw2; Var lpdwFrequency: DWord ): HResult; StdCall;
                                 GetScanLine: Function( idd: IDirectDraw2; Var lpdwScanLine: DWord ): HResult; StdCall;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw2; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                 Initialize: Function( idd: IDirectDraw2; lpGUID: PGUID ): HResult; StdCall;
                                 RestoreDisplayMode: Function( idd: IDirectDraw2 ): HResult; StdCall;
                                 SetCooperativeLevel: Function( idd: IDirectDraw2; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                 SetDisplayMode: Function( idd: IDirectDraw2; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; StdCall;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw2; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw2; Var lpDDSCaps: TDDSCaps; Var lpdwTotal, lpdwFree: DWord ): HResult; StdCall;
                                {$Else}
                                {$IfDef Delphi}
                                 QueryInterface: Function( idd: IDirectDraw2; Const IID: TGUID; Var obj ): HResult; StdCall;
                                 AddRef: Function( idd: IDirectDraw2 ): LongInt; StdCall;
                                 Release: Function( idd: IDirectDraw2 ): LongInt; StdCall;
                                 Compact: Function( idd: IDirectDraw2 ): HResult; StdCall;
                                 CreateClipper: Function( idd: IDirectDraw2; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreatePalette: Function( idd: IDirectDraw2; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreateSurface: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc; Var lplpDDSurface: IDirectDrawSurface; pUnkOuter: IUnknown ): HResult; StdCall;
                                 DuplicateSurface: Function( idd: IDirectDraw2; lpDDSurface: IDirectDrawSurface; Var lplpDupDDSurface: IDirectDrawSurface ): HResult; StdCall;
                                 EnumDisplayModes: Function( idd: IDirectDraw2; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback ): HResult; StdCall;
                                 EnumSurfaces: Function( idd: IDirectDraw2; dwFlags: DWord; Var lpDDSD: TDDSurfaceDesc; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                 FlipToGDISurface: Function( idd: IDirectDraw2 ): HResult; StdCall;
                                 GetCaps: Function( idd: IDirectDraw2; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                 GetDisplayMode: Function( idd: IDirectDraw2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                 GetFourCCCodes: Function( idd: IDirectDraw2; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                 GetGDISurface: Function( idd: IDirectDraw2; Var lplpGDIDDSSurface: IDirectDrawSurface ): HResult; StdCall;
                                 GetMonitorFrequency: Function( idd: IDirectDraw2; Var lpdwFrequency: DWord ): HResult; StdCall;
                                 GetScanLine: Function( idd: IDirectDraw2; Var lpdwScanLine: DWord ): HResult; StdCall;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw2; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                 Initialize: Function( idd: IDirectDraw2; lpGUID: PGUID ): HResult; StdCall;
                                 RestoreDisplayMode: Function( idd: IDirectDraw2 ): HResult; StdCall;
                                 SetCooperativeLevel: Function( idd: IDirectDraw2; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                 SetDisplayMode: Function( idd: IDirectDraw2; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; StdCall;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw2; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw2; Var lpDDSCaps: TDDSCaps; Var lpdwTotal, lpdwFree: DWord ): HResult; StdCall;
                                {$Else}
                                 Not yet implemented.
                                {$EndIf} {D}
                                {$EndIf} {FP}
                                {$EndIf} {VP}
                                {$EndIf} {SP}
                               End;
      IDirectDraw4_Interface = ^IDirectDraw4_Structure;
      IDirectDraw4_Structure = packed Record
                                { IDirectDraw4 methods }
                                {$IfDef SpeedPascal}
                                 QueryInterface: Function( idd: IDirectDraw4; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                 AddRef: Function( idd: IDirectDraw4 ): LongInt; APIEntry;
                                 Release: Function( idd: IDirectDraw4 ): LongInt; APIEntry;
                                 Compact: Function( idd: IDirectDraw4 ): HResult; APIEntry;
                                 CreateClipper: Function( idd: IDirectDraw4; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 CreatePalette: Function( idd: IDirectDraw4; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 CreateSurface: Function( idd: IDirectDraw4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface4; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 DuplicateSurface: Function( idd: IDirectDraw4; lpDDSurface: IDirectDrawSurface4; Var lplpDupDDSurface: IDirectDrawSurface4 ): HResult; APIEntry;
                                 EnumDisplayModes: Function( idd: IDirectDraw4; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult; APIEntry;
                                 EnumSurfaces: Function( idd: IDirectDraw4; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback2 ): HResult; APIEntry;
                                 FlipToGDISurface: Function( idd: IDirectDraw4 ): HResult; APIEntry;
                                 GetCaps: Function( idd: IDirectDraw4; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; APIEntry;
                                 GetDisplayMode: Function( idd: IDirectDraw4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; APIEntry;
                                 GetFourCCCodes: Function( idd: IDirectDraw4; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; APIEntry;
                                 GetGDISurface: Function( idd: IDirectDraw4; Var lplpGDIDDSSurface: IDirectDrawSurface4 ): HResult; APIEntry;
                                 GetMonitorFrequency: Function( idd: IDirectDraw4; Var lpdwFrequency: DWord ): HResult; APIEntry;
                                 GetScanLine: Function( idd: IDirectDraw4; Var lpdwScanLine: DWord ): HResult; APIEntry;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw4; Var lpbIsInVB: BOOL ): HResult; APIEntry;
                                 Initialize: Function( idd: IDirectDraw4; lpGUID: PGUID ): HResult; APIEntry;
                                 RestoreDisplayMode: Function( idd: IDirectDraw4 ): HResult; APIEntry;
                                 SetCooperativeLevel: Function( idd: IDirectDraw4; My_hWnd: HWnd; dwFlags: DWord ): HResult; APIEntry;
                                 SetDisplayMode: Function( idd: IDirectDraw4; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; APIEntry;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw4; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw4; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult; APIEntry;
                                { Added in the v4 Interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw4; My_hdc: HDC; Var lpDDS4: IDirectDrawSurface4 ): HResult; APIEntry;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw4 ): HResult; APIEntry;
                                 TestCooperativeLevel: Function( idd: IDirectDraw4 ): HResult; APIEntry;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw4; Var lpdddi: TDDDeviceIdentifier; dwFlags: DWord ): HResult; APIEntry;
                                {$Else}
                                {$IfDef VirtualPascal}
                                {&StdCall+}
                                 QueryInterface: Function( idd: IDirectDraw4; Const IID: TGUID; Var obj ): HResult;
                                 AddRef: Function( idd: IDirectDraw4 ): LongInt;
                                 Release: Function( idd: IDirectDraw4 ): LongInt;
                                 Compact: Function( idd: IDirectDraw4 ): HResult;
                                 CreateClipper: Function( idd: IDirectDraw4; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult;
                                 CreatePalette: Function( idd: IDirectDraw4; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult;
                                 CreateSurface: Function( idd: IDirectDraw4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface4; pUnkOuter: IUnknown ): HResult;
                                 DuplicateSurface: Function( idd: IDirectDraw4; lpDDSurface: IDirectDrawSurface4; Var lplpDupDDSurface: IDirectDrawSurface4 ): HResult;
                                 EnumDisplayModes: Function( idd: IDirectDraw4; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult;
                                 EnumSurfaces: Function( idd: IDirectDraw4; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback2 ): HResult;
                                 FlipToGDISurface: Function( idd: IDirectDraw4 ): HResult;
                                 GetCaps: Function( idd: IDirectDraw4; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult;
                                 GetDisplayMode: Function( idd: IDirectDraw4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult;
                                 GetFourCCCodes: Function( idd: IDirectDraw4; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult;
                                 GetGDISurface: Function( idd: IDirectDraw4; Var lplpGDIDDSSurface: IDirectDrawSurface4 ): HResult;
                                 GetMonitorFrequency: Function( idd: IDirectDraw4; Var lpdwFrequency: DWord ): HResult;
                                 GetScanLine: Function( idd: IDirectDraw4; Var lpdwScanLine: DWord ): HResult;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw4; Var lpbIsInVB: BOOL ): HResult;
                                 Initialize: Function( idd: IDirectDraw4; lpGUID: PGUID ): HResult;
                                 RestoreDisplayMode: Function( idd: IDirectDraw4 ): HResult;
                                 SetCooperativeLevel: Function( idd: IDirectDraw4; My_hWnd: HWnd; dwFlags: DWord ): HResult;
                                 SetDisplayMode: Function( idd: IDirectDraw4; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw4; dwFlags: DWord; hEvent: THandle ): HResult;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw4; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult;
                                { Added in the v4 Interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw4; My_hdc: HDC; Var lpDDS4: IDirectDrawSurface4 ): HResult;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw4 ): HResult;
                                 TestCooperativeLevel: Function( idd: IDirectDraw4 ): HResult;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw4; Var lpdddi: TDDDeviceIdentifier; dwFlags: DWord ): HResult;
                                {&StdCall-}
                                {$Else}
                                {$IfDef FreePascal}
                                 QueryInterface: Function( idd: IDirectDraw4; Const IID: TGUID; Var obj ): HResult; StdCall;
                                 AddRef: Function( idd: IDirectDraw4 ): LongInt; StdCall;
                                 Release: Function( idd: IDirectDraw4 ): LongInt; StdCall;
                                 Compact: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 CreateClipper: Function( idd: IDirectDraw4; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreatePalette: Function( idd: IDirectDraw4; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreateSurface: Function( idd: IDirectDraw4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface4; pUnkOuter: IUnknown ): HResult; StdCall;
                                 DuplicateSurface: Function( idd: IDirectDraw4; lpDDSurface: IDirectDrawSurface4; Var lplpDupDDSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                 EnumDisplayModes: Function( idd: IDirectDraw4; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult; StdCall;
                                 EnumSurfaces: Function( idd: IDirectDraw4; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback2 ): HResult; StdCall;
                                 FlipToGDISurface: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 GetCaps: Function( idd: IDirectDraw4; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                 GetDisplayMode: Function( idd: IDirectDraw4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                 GetFourCCCodes: Function( idd: IDirectDraw4; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                 GetGDISurface: Function( idd: IDirectDraw4; Var lplpGDIDDSSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                 GetMonitorFrequency: Function( idd: IDirectDraw4; Var lpdwFrequency: DWord ): HResult; StdCall;
                                 GetScanLine: Function( idd: IDirectDraw4; Var lpdwScanLine: DWord ): HResult; StdCall;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw4; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                 Initialize: Function( idd: IDirectDraw4; lpGUID: PGUID ): HResult; StdCall;
                                 RestoreDisplayMode: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 SetCooperativeLevel: Function( idd: IDirectDraw4; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                 SetDisplayMode: Function( idd: IDirectDraw4; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; StdCall;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw4; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw4; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult; StdCall;
                                { Added in the v4 Interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw4; My_hdc: HDC; Var lpDDS4: IDirectDrawSurface4 ): HResult; StdCall;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 TestCooperativeLevel: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw4; Var lpdddi: TDDDeviceIdentifier; dwFlags: DWord ): HResult; StdCall;
                                {$Else}
                                {$IfDef Delphi}
                                 QueryInterface: Function( idd: IDirectDraw4; Const IID: TGUID; Var obj ): HResult; StdCall;
                                 AddRef: Function( idd: IDirectDraw4 ): LongInt; StdCall;
                                 Release: Function( idd: IDirectDraw4 ): LongInt; StdCall;
                                 Compact: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 CreateClipper: Function( idd: IDirectDraw4; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreatePalette: Function( idd: IDirectDraw4; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreateSurface: Function( idd: IDirectDraw4; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface4; pUnkOuter: IUnknown ): HResult; StdCall;
                                 DuplicateSurface: Function( idd: IDirectDraw4; lpDDSurface: IDirectDrawSurface4; Var lplpDupDDSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                 EnumDisplayModes: Function( idd: IDirectDraw4; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult; StdCall;
                                 EnumSurfaces: Function( idd: IDirectDraw4; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback2 ): HResult; StdCall;
                                 FlipToGDISurface: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 GetCaps: Function( idd: IDirectDraw4; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                 GetDisplayMode: Function( idd: IDirectDraw4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                 GetFourCCCodes: Function( idd: IDirectDraw4; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                 GetGDISurface: Function( idd: IDirectDraw4; Var lplpGDIDDSSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                 GetMonitorFrequency: Function( idd: IDirectDraw4; Var lpdwFrequency: DWord ): HResult; StdCall;
                                 GetScanLine: Function( idd: IDirectDraw4; Var lpdwScanLine: DWord ): HResult; StdCall;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw4; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                 Initialize: Function( idd: IDirectDraw4; lpGUID: PGUID ): HResult; StdCall;
                                 RestoreDisplayMode: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 SetCooperativeLevel: Function( idd: IDirectDraw4; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                 SetDisplayMode: Function( idd: IDirectDraw4; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; StdCall;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw4; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw4; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult; StdCall;
                                { Added in the v4 Interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw4; My_hdc: HDC; Var lpDDS4: IDirectDrawSurface4 ): HResult; StdCall;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 TestCooperativeLevel: Function( idd: IDirectDraw4 ): HResult; StdCall;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw4; Var lpdddi: TDDDeviceIdentifier; dwFlags: DWord ): HResult; StdCall;
                                {$Else}
                                 Not yet implemented.
                                {$EndIf} {D}
                                {$EndIf} {FP}
                                {$EndIf} {VP}
                                {$EndIf} {SP}
                               End;
      IDirectDraw7_Interface = ^IDirectDraw7_Structure;
      IDirectDraw7_Structure = packed Record
                                { IDirectDraw7 methods }
                                {$IfDef SpeedPascal}
                                 QueryInterface: Function( idd: IDirectDraw7; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                 AddRef: Function( idd: IDirectDraw7 ): LongInt; APIEntry;
                                 Release: Function( idd: IDirectDraw7 ): LongInt; APIEntry;
                                 Compact: Function( idd: IDirectDraw7 ): HResult; APIEntry;
                                 CreateClipper: Function( idd: IDirectDraw7; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 CreatePalette: Function( idd: IDirectDraw7; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 CreateSurface: Function( idd: IDirectDraw7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface7; pUnkOuter: IUnknown ): HResult; APIEntry;
                                 DuplicateSurface: Function( idd: IDirectDraw7; lpDDSurface: IDirectDrawSurface7; Var lplpDupDDSurface: IDirectDrawSurface7 ): HResult; APIEntry;
                                 EnumDisplayModes: Function( idd: IDirectDraw7; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult; APIEntry;
                                 EnumSurfaces: Function( idd: IDirectDraw7; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback7 ): HResult; APIEntry;
                                 FlipToGDISurface: Function( idd: IDirectDraw7 ): HResult; APIEntry;
                                 GetCaps: Function( idd: IDirectDraw7; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; APIEntry;
                                 GetDisplayMode: Function( idd: IDirectDraw7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; APIEntry;
                                 GetFourCCCodes: Function( idd: IDirectDraw7; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; APIEntry;
                                 GetGDISurface: Function( idd: IDirectDraw7; Var lplpGDIDDSSurface: IDirectDrawSurface7 ): HResult; APIEntry;
                                 GetMonitorFrequency: Function( idd: IDirectDraw7; Var lpdwFrequency: DWord ): HResult; APIEntry;
                                 GetScanLine: Function( idd: IDirectDraw7; Var lpdwScanLine: DWord ): HResult; APIEntry;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw7; Var lpbIsInVB: BOOL ): HResult; APIEntry;
                                 Initialize: Function( idd: IDirectDraw7; lpGUID: PGUID ): HResult; APIEntry;
                                 RestoreDisplayMode: Function( idd: IDirectDraw7 ): HResult; APIEntry;
                                 SetCooperativeLevel: Function( idd: IDirectDraw7; My_hWnd: HWnd; dwFlags: DWord ): HResult; APIEntry;
                                 SetDisplayMode: Function( idd: IDirectDraw7; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; APIEntry;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw7; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw7; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult; APIEntry;
                                { Added in the v4 interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw7; My_hdc: HDC; Var lpDDS: IDirectDrawSurface7 ): HResult; APIEntry;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw7 ): HResult; APIEntry;
                                 TestCooperativeLevel: Function( idd: IDirectDraw7 ): HResult; APIEntry;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw7; Var lpdddi: TDDDeviceIdentifier2; dwFlags: DWord ): HResult; APIEntry;
                                { Added in the v7 interface }
                                 StartModeTest: Function( idd: IDirectDraw7; Const lpModesToTest; dwNumEntries, dwFlags: DWord ): HResult; APIEntry;
                                 EvaluateMode: Function( idd: IDirectDraw7; dwFlags: DWord; Var pSecondsUntilTimeout: DWord ): HResult; APIEntry;
                                {$Else}
                                {$IfDef VirtualPascal}
                                {&StdCall+}
                                 QueryInterface: Function( idd: IDirectDraw7; Const IID: TGUID; Var obj ): HResult;
                                 AddRef: Function( idd: IDirectDraw7 ): LongInt;
                                 Release: Function( idd: IDirectDraw7 ): LongInt;
                                 Compact: Function( idd: IDirectDraw7 ): HResult;
                                 CreateClipper: Function( idd: IDirectDraw7; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult;
                                 CreatePalette: Function( idd: IDirectDraw7; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult;
                                 CreateSurface: Function( idd: IDirectDraw7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface7; pUnkOuter: IUnknown ): HResult;
                                 DuplicateSurface: Function( idd: IDirectDraw7; lpDDSurface: IDirectDrawSurface7; Var lplpDupDDSurface: IDirectDrawSurface7 ): HResult;
                                 EnumDisplayModes: Function( idd: IDirectDraw7; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult;
                                 EnumSurfaces: Function( idd: IDirectDraw7; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback7 ): HResult;
                                 FlipToGDISurface: Function( idd: IDirectDraw7 ): HResult;
                                 GetCaps: Function( idd: IDirectDraw7; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult;
                                 GetDisplayMode: Function( idd: IDirectDraw7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult;
                                 GetFourCCCodes: Function( idd: IDirectDraw7; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult;
                                 GetGDISurface: Function( idd: IDirectDraw7; Var lplpGDIDDSSurface: IDirectDrawSurface7 ): HResult;
                                 GetMonitorFrequency: Function( idd: IDirectDraw7; Var lpdwFrequency: DWord ): HResult;
                                 GetScanLine: Function( idd: IDirectDraw7; Var lpdwScanLine: DWord ): HResult;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw7; Var lpbIsInVB: BOOL ): HResult;
                                 Initialize: Function( idd: IDirectDraw7; lpGUID: PGUID ): HResult;
                                 RestoreDisplayMode: Function( idd: IDirectDraw7 ): HResult;
                                 SetCooperativeLevel: Function( idd: IDirectDraw7; My_hWnd: HWnd; dwFlags: DWord ): HResult;
                                 SetDisplayMode: Function( idd: IDirectDraw7; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw7; dwFlags: DWord; hEvent: THandle ): HResult;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw7; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult;
                                { Added in the v4 interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw7; My_hdc: HDC; Var lpDDS: IDirectDrawSurface7 ): HResult;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw7 ): HResult;
                                 TestCooperativeLevel: Function( idd: IDirectDraw7 ): HResult;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw7; Var lpdddi: TDDDeviceIdentifier2; dwFlags: DWord ): HResult;
                                { Added in the v7 interface }
                                 StartModeTest: Function( idd: IDirectDraw7; Const lpModesToTest; dwNumEntries, dwFlags: DWord ): HResult;
                                 EvaluateMode: Function( idd: IDirectDraw7; dwFlags: DWord; Var pSecondsUntilTimeout: DWord ): HResult;
                                {&StdCall-}
                                {$Else}
                                {$IfDef FreePascal}
                                 QueryInterface: Function( idd: IDirectDraw7; Const IID: TGUID; Var obj ): HResult; StdCall;
                                 AddRef: Function( idd: IDirectDraw7 ): LongInt; StdCall;
                                 Release: Function( idd: IDirectDraw7 ): LongInt; StdCall;
                                 Compact: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 CreateClipper: Function( idd: IDirectDraw7; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreatePalette: Function( idd: IDirectDraw7; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreateSurface: Function( idd: IDirectDraw7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface7; pUnkOuter: IUnknown ): HResult; StdCall;
                                 DuplicateSurface: Function( idd: IDirectDraw7; lpDDSurface: IDirectDrawSurface7; Var lplpDupDDSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                 EnumDisplayModes: Function( idd: IDirectDraw7; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult; StdCall;
                                 EnumSurfaces: Function( idd: IDirectDraw7; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback7 ): HResult; StdCall;
                                 FlipToGDISurface: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 GetCaps: Function( idd: IDirectDraw7; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                 GetDisplayMode: Function( idd: IDirectDraw7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                 GetFourCCCodes: Function( idd: IDirectDraw7; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                 GetGDISurface: Function( idd: IDirectDraw7; Var lplpGDIDDSSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                 GetMonitorFrequency: Function( idd: IDirectDraw7; Var lpdwFrequency: DWord ): HResult; StdCall;
                                 GetScanLine: Function( idd: IDirectDraw7; Var lpdwScanLine: DWord ): HResult; StdCall;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw7; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                 Initialize: Function( idd: IDirectDraw7; lpGUID: PGUID ): HResult; StdCall;
                                 RestoreDisplayMode: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 SetCooperativeLevel: Function( idd: IDirectDraw7; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                 SetDisplayMode: Function( idd: IDirectDraw7; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; StdCall;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw7; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw7; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult; StdCall;
                                { Added in the v4 interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw7; My_hdc: HDC; Var lpDDS: IDirectDrawSurface7 ): HResult; StdCall;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 TestCooperativeLevel: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw7; Var lpdddi: TDDDeviceIdentifier2; dwFlags: DWord ): HResult; StdCall;
                                { Added in the v7 interface }
                                 StartModeTest: Function( idd: IDirectDraw7; Const lpModesToTest; dwNumEntries, dwFlags: DWord ): HResult; StdCall;
                                 EvaluateMode: Function( idd: IDirectDraw7; dwFlags: DWord; Var pSecondsUntilTimeout: DWord ): HResult; StdCall;
                                {$Else}
                                {$IfDef Delphi}
                                 QueryInterface: Function( idd: IDirectDraw7; Const IID: TGUID; Var obj ): HResult; StdCall;
                                 AddRef: Function( idd: IDirectDraw7 ): LongInt; StdCall;
                                 Release: Function( idd: IDirectDraw7 ): LongInt; StdCall;
                                 Compact: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 CreateClipper: Function( idd: IDirectDraw7; dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreatePalette: Function( idd: IDirectDraw7; dwFlags: DWord; lpColorTable: Pointer; Var lplpDDPalette: IDirectDrawPalette; pUnkOuter: IUnknown ): HResult; StdCall;
                                 CreateSurface: Function( idd: IDirectDraw7; Const lpDDSurfaceDesc: TDDSurfaceDesc2; Var lplpDDSurface: IDirectDrawSurface7; pUnkOuter: IUnknown ): HResult; StdCall;
                                 DuplicateSurface: Function( idd: IDirectDraw7; lpDDSurface: IDirectDrawSurface7; Var lplpDupDDSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                 EnumDisplayModes: Function( idd: IDirectDraw7; dwFlags: DWord; lpDDSurfaceDesc: PDDSurfaceDesc2; lpContext: Pointer; lpEnumModesCallback: TDDEnumModesCallback2 ): HResult; StdCall;
                                 EnumSurfaces: Function( idd: IDirectDraw7; dwFlags: DWord; Const lpDDSD: TDDSurfaceDesc2; lpContext: Pointer; lpEnumCallback: TDDEnumSurfacesCallback7 ): HResult; StdCall;
                                 FlipToGDISurface: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 GetCaps: Function( idd: IDirectDraw7; lpDDDriverCaps, lpDDHELCaps: PDDCaps ): HResult; StdCall;
                                 GetDisplayMode: Function( idd: IDirectDraw7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                 GetFourCCCodes: Function( idd: IDirectDraw7; Var lpNumCodes: DWord; lpCodes: PDWord ): HResult; StdCall;
                                 GetGDISurface: Function( idd: IDirectDraw7; Var lplpGDIDDSSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                 GetMonitorFrequency: Function( idd: IDirectDraw7; Var lpdwFrequency: DWord ): HResult; StdCall;
                                 GetScanLine: Function( idd: IDirectDraw7; Var lpdwScanLine: DWord ): HResult; StdCall;
                                 GetVerticalBlankStatus: Function( idd: IDirectDraw7; Var lpbIsInVB: BOOL ): HResult; StdCall;
                                 Initialize: Function( idd: IDirectDraw7; lpGUID: PGUID ): HResult; StdCall;
                                 RestoreDisplayMode: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 SetCooperativeLevel: Function( idd: IDirectDraw7; My_hWnd: HWnd; dwFlags: DWord ): HResult; StdCall;
                                 SetDisplayMode: Function( idd: IDirectDraw7; dwWidth, dwHeight, dwBPP, dwRefreshRate, dwFlags: DWord ): HResult; StdCall;
                                 WaitForVerticalBlank: Function( idd: IDirectDraw7; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                { Added in the v2 interface }
                                 GetAvailableVidMem: Function( idd: IDirectDraw7; Const lpDDSCaps: TDDSCaps2; Var lpdwTotal, lpdwFree: DWord ): HResult; StdCall;
                                { Added in the v4 interface }
                                 GetSurfaceFromDC: Function( idd: IDirectDraw7; My_hdc: HDC; Var lpDDS: IDirectDrawSurface7 ): HResult; StdCall;
                                 RestoreAllSurfaces: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 TestCooperativeLevel: Function( idd: IDirectDraw7 ): HResult; StdCall;
                                 GetDeviceIdentifier: Function( idd: IDirectDraw7; Var lpdddi: TDDDeviceIdentifier2; dwFlags: DWord ): HResult; StdCall;
                                { Added in the v7 interface }
                                 StartModeTest: Function( idd: IDirectDraw7; Const lpModesToTest; dwNumEntries, dwFlags: DWord ): HResult; StdCall;
                                 EvaluateMode: Function( idd: IDirectDraw7; dwFlags: DWord; Var pSecondsUntilTimeout: DWord ): HResult; StdCall;
                                {$Else}
                                 Not yet implemented.
                                {$EndIf} {D}
                                {$EndIf} {FP}
                                {$EndIf} {VP}
                                {$EndIf} {SP}
                               End;

     { IDirectDrawPalette }
      IDirectDrawPalette_Interface = ^IDirectDrawPalette_Structure;
      IDirectDrawPalette_Structure = packed Record
                                      { IDirectDrawPalette methods }
                                      {$IfDef SpeedPascal}
                                       QueryInterface: Function( idd: IDirectDrawPalette; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                       AddRef: Function( idd: IDirectDrawPalette ): LongInt; APIEntry;
                                       Release: Function( idd: IDirectDrawPalette ): LongInt; APIEntry;
                                       GetCaps: Function( idd: IDirectDrawPalette; Var lpdwCaps: DWord ): HResult; APIEntry;
                                       GetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwBase, dwNumEntries: DWord; lpEntries: Pointer ): HResult; APIEntry;
                                       Initialize: Function( idd: IDirectDrawPalette; lpDD: IDirectDraw; dwFlags: DWord; lpDDColorTable: Pointer ): HResult; APIEntry;
                                       SetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwStartingEntry, dwCount: DWord; lpEntries: Pointer ): HResult; APIEntry;
                                      {$Else}
                                      {$IfDef VirtualPascal}
                                      {&StdCall+}
                                       QueryInterface: Function( idd: IDirectDrawPalette; Const IID: TGUID; Var obj ): HResult;
                                       AddRef: Function( idd: IDirectDrawPalette ): LongInt;
                                       Release: Function( idd: IDirectDrawPalette ): LongInt;
                                       GetCaps: Function( idd: IDirectDrawPalette; Var lpdwCaps: DWord ): HResult;
                                       GetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwBase, dwNumEntries: DWord; lpEntries: Pointer ): HResult;
                                       Initialize: Function( idd: IDirectDrawPalette; lpDD: IDirectDraw; dwFlags: DWord; lpDDColorTable: Pointer ): HResult;
                                       SetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwStartingEntry, dwCount: DWord; lpEntries: Pointer ): HResult;
                                      {&StdCall-}
                                      {$Else}
                                      {$IfDef FreePascal}
                                       QueryInterface: Function( idd: IDirectDrawPalette; Const IID: TGUID; Var obj ): HResult; StdCall;
                                       AddRef: Function( idd: IDirectDrawPalette ): LongInt; StdCall;
                                       Release: Function( idd: IDirectDrawPalette ): LongInt; StdCall;
                                       GetCaps: Function( idd: IDirectDrawPalette; Var lpdwCaps: DWord ): HResult; StdCall;
                                       GetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwBase, dwNumEntries: DWord; lpEntries: Pointer ): HResult; StdCall;
                                       Initialize: Function( idd: IDirectDrawPalette; lpDD: IDirectDraw; dwFlags: DWord; lpDDColorTable: Pointer ): HResult; StdCall;
                                       SetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwStartingEntry, dwCount: DWord; lpEntries: Pointer ): HResult; StdCall;
                                      {$Else}
                                      {$IfDef Delphi}
                                       QueryInterface: Function( idd: IDirectDrawPalette; Const IID: TGUID; Var obj ): HResult; StdCall;
                                       AddRef: Function( idd: IDirectDrawPalette ): LongInt; StdCall;
                                       Release: Function( idd: IDirectDrawPalette ): LongInt; StdCall;
                                       GetCaps: Function( idd: IDirectDrawPalette; Var lpdwCaps: DWord ): HResult; StdCall;
                                       GetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwBase, dwNumEntries: DWord; lpEntries: Pointer ): HResult; StdCall;
                                       Initialize: Function( idd: IDirectDrawPalette; lpDD: IDirectDraw; dwFlags: DWord; lpDDColorTable: Pointer ): HResult; StdCall;
                                       SetEntries: Function( idd: IDirectDrawPalette; dwFlags, dwStartingEntry, dwCount: DWord; lpEntries: Pointer ): HResult; StdCall;
                                      {$Else}
                                       Not yet implemented.
                                      {$EndIf} {D}
                                      {$EndIf} {FP}
                                      {$EndIf} {VP}
                                      {$EndIf} {SP}
                                     End;

     { IDirectDrawClipper }
      IDirectDrawClipper_Interface = ^IDirectDrawClipper_Structure;
      IDirectDrawClipper_Structure = packed Record
                                      { IDirectDrawClipper methods }
                                      {$IfDef SpeedPascal}
                                       QueryInterface: Function( idd: IDirectDrawClipper; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                       AddRef: Function( idd: IDirectDrawClipper ): LongInt; APIEntry;
                                       Release: Function( idd: IDirectDrawClipper ): LongInt; APIEntry;
                                       GetClipList: Function( idd: IDirectDrawClipper; lpRect: PRect; lpClipList: PRgnData; Var lpdwSize: DWord ): HResult; APIEntry;
                                       GetHWnd: Function( idd: IDirectDrawClipper; Var lphWnd: HWnd ): HResult; APIEntry;
                                       Initialize: Function( idd: IDirectDrawClipper; lpDD: IDirectDraw; dwFlags: DWord ): HResult; APIEntry;
                                       IsClipListChanged: Function( idd: IDirectDrawClipper; Var lpbChanged: BOOL ): HResult; APIEntry;
                                       SetClipList: Function( idd: IDirectDrawClipper; lpClipList: PRgnData; dwFlags: DWord ): HResult; APIEntry;
                                       SetHWnd: Function( idd: IDirectDrawClipper; dwFlags: DWord; My_hWnd: HWnd ): HResult; APIEntry;
                                      {$Else}
                                      {$IfDef VirtualPascal}
                                      {&StdCall+}
                                       QueryInterface: Function( idd: IDirectDrawClipper; Const IID: TGUID; Var obj ): HResult;
                                       AddRef: Function( idd: IDirectDrawClipper ): LongInt;
                                       Release: Function( idd: IDirectDrawClipper ): LongInt;
                                       GetClipList: Function( idd: IDirectDrawClipper; lpRect: PRect; lpClipList: PRgnData; Var lpdwSize: DWord ): HResult;
                                       GetHWnd: Function( idd: IDirectDrawClipper; Var lphWnd: HWnd ): HResult;
                                       Initialize: Function( idd: IDirectDrawClipper; lpDD: IDirectDraw; dwFlags: DWord ): HResult;
                                       IsClipListChanged: Function( idd: IDirectDrawClipper; Var lpbChanged: BOOL ): HResult;
                                       SetClipList: Function( idd: IDirectDrawClipper; lpClipList: PRgnData; dwFlags: DWord ): HResult;
                                       SetHWnd: Function( idd: IDirectDrawClipper; dwFlags: DWord; My_hWnd: HWnd ): HResult;
                                      {&StdCall-}
                                      {$Else}
                                      {$IfDef FreePascal}
                                       QueryInterface: Function( idd: IDirectDrawClipper; Const IID: TGUID; Var obj ): HResult; StdCall;
                                       AddRef: Function( idd: IDirectDrawClipper ): LongInt; StdCall;
                                       Release: Function( idd: IDirectDrawClipper ): LongInt; StdCall;
                                       GetClipList: Function( idd: IDirectDrawClipper; lpRect: PRect; lpClipList: PRgnData; Var lpdwSize: DWord ): HResult; StdCall;
                                       GetHWnd: Function( idd: IDirectDrawClipper; Var lphWnd: HWnd ): HResult; StdCall;
                                       Initialize: Function( idd: IDirectDrawClipper; lpDD: IDirectDraw; dwFlags: DWord ): HResult; StdCall;
                                       IsClipListChanged: Function( idd: IDirectDrawClipper; Var lpbChanged: BOOL ): HResult; StdCall;
                                       SetClipList: Function( idd: IDirectDrawClipper; lpClipList: PRgnData; dwFlags: DWord ): HResult; StdCall;
                                       SetHWnd: Function( idd: IDirectDrawClipper; dwFlags: DWord; My_hWnd: HWnd ): HResult; StdCall;
                                      {$Else}
                                      {$IfDef Delphi}
                                       QueryInterface: Function( idd: IDirectDrawClipper; Const IID: TGUID; Var obj ): HResult; StdCall;
                                       AddRef: Function( idd: IDirectDrawClipper ): LongInt; StdCall;
                                       Release: Function( idd: IDirectDrawClipper ): LongInt; StdCall;
                                       GetClipList: Function( idd: IDirectDrawClipper; lpRect: PRect; lpClipList: PRgnData; Var lpdwSize: DWord ): HResult; StdCall;
                                       GetHWnd: Function( idd: IDirectDrawClipper; Var lphWnd: HWnd ): HResult; StdCall;
                                       Initialize: Function( idd: IDirectDrawClipper; lpDD: IDirectDraw; dwFlags: DWord ): HResult; StdCall;
                                       IsClipListChanged: Function( idd: IDirectDrawClipper; Var lpbChanged: BOOL ): HResult; StdCall;
                                       SetClipList: Function( idd: IDirectDrawClipper; lpClipList: PRgnData; dwFlags: DWord ): HResult; StdCall;
                                       SetHWnd: Function( idd: IDirectDrawClipper; dwFlags: DWord; My_hWnd: HWnd ): HResult; StdCall;
                                      {$Else}
                                       Not yet implemented.
                                      {$EndIf} {D}
                                      {$EndIf} {FP}
                                      {$EndIf} {VP}
                                      {$EndIf} {SP}
                                     End;

     { IDirectDrawSurface and related interfaces }
      IDirectDrawSurface_Interface = ^IDirectDrawSurface_Structure;
      IDirectDrawSurface_Structure = packed Record
                                      { IDirectDrawSurface methods }
                                      {$IfDef SpeedPascal}
                                       QueryInterface: Function( idd: IDirectDrawSurface; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                       AddRef: Function( idd: IDirectDrawSurface ): LongInt; APIEntry;
                                       Release: Function( idd: IDirectDrawSurface ): LongInt; APIEntry;
                                       AddAttachedSurface: Function( idd: IDirectDrawSurface; lpDDSAttachedSurface: IDirectDrawSurface ): HResult; APIEntry;
                                       AddOverlayDirtyRect: Function( idd: IDirectDrawSurface; Const lpRect: TRect ): HResult; APIEntry;
                                       Blt: Function( idd: IDirectDrawSurface; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; APIEntry;
                                       BltBatch: Function( idd: IDirectDrawSurface; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; APIEntry;
                                       BltFast: Function( idd: IDirectDrawSurface; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwTrans: DWord ): HResult; APIEntry;
                                       DeleteAttachedSurface: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface ): HResult; APIEntry;
                                       EnumAttachedSurfaces: Function( idd: IDirectDrawSurface; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                       EnumOverlayZOrders: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                       Flip: Function( idd: IDirectDrawSurface; lpDDSurfaceTargetOverride: IDirectDrawSurface; dwFlags: DWord ): HResult; APIEntry;
                                       GetAttachedSurface: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface ): HResult; APIEntry;
                                       GetBltStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; APIEntry;
                                       GetCaps: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps ): HResult; APIEntry;
                                       GetClipper: Function( idd: IDirectDrawSurface; Var lplpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                       GetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; APIEntry;
                                       GetDC: Function( idd: IDirectDrawSurface; Var lphDC: HDC ): HResult; APIEntry;
                                       GetFlipStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; APIEntry;
                                       GetOverlayPosition: Function( idd: IDirectDrawSurface; Var lplX, lplY: LongInt ): HResult; APIEntry;
                                       GetPalette: Function( idd: IDirectDrawSurface; Var lplpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                       GetPixelFormat: Function( idd: IDirectDrawSurface; Var lpDDPixelFormat: TDDPixelFormat ): HResult; APIEntry;
                                       GetSurfaceDesc: Function( idd: IDirectDrawSurface; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                       Initialize: Function( idd: IDirectDrawSurface; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                       IsLost: Function( idd: IDirectDrawSurface ): HResult; APIEntry;
                                       Lock: Function( idd: IDirectDrawSurface; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                       ReleaseDC: Function( idd: IDirectDrawSurface; My_hDC: HDC ): HResult; APIEntry;
                                       _Restore: Function( idd: IDirectDrawSurface ): HResult; APIEntry;
                                       SetClipper: Function( idd: IDirectDrawSurface; lpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                       SetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; APIEntry;
                                       SetOverlayPosition: Function( idd: IDirectDrawSurface; lX, lY: LongInt ): HResult; APIEntry;
                                       SetPalette: Function( idd: IDirectDrawSurface; lpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                       Unlock: Function( idd: IDirectDrawSurface; lpSurfaceData: Pointer ): HResult; APIEntry;
                                       UpdateOverlay: Function( idd: IDirectDrawSurface; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; APIEntry;
                                       UpdateOverlayDisplay: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; APIEntry;
                                       UpdateOverlayZOrder: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSReference: IDirectDrawSurface ): HResult; APIEntry;
                                      {$Else}
                                      {$IfDef VirtualPascal}
                                      {&StdCall+}
                                       QueryInterface: Function( idd: IDirectDrawSurface; Const IID: TGUID; Var obj ): HResult;
                                       AddRef: Function( idd: IDirectDrawSurface ): LongInt;
                                       Release: Function( idd: IDirectDrawSurface ): LongInt;
                                       AddAttachedSurface: Function( idd: IDirectDrawSurface; lpDDSAttachedSurface: IDirectDrawSurface ): HResult;
                                       AddOverlayDirtyRect: Function( idd: IDirectDrawSurface; Const lpRect: TRect ): HResult;
                                       Blt: Function( idd: IDirectDrawSurface; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult;
                                       BltBatch: Function( idd: IDirectDrawSurface; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult;
                                       BltFast: Function( idd: IDirectDrawSurface; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwTrans: DWord ): HResult;
                                       DeleteAttachedSurface: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface ): HResult;
                                       EnumAttachedSurfaces: Function( idd: IDirectDrawSurface; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult;
                                       EnumOverlayZOrders: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult;
                                       Flip: Function( idd: IDirectDrawSurface; lpDDSurfaceTargetOverride: IDirectDrawSurface; dwFlags: DWord ): HResult;
                                       GetAttachedSurface: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface ): HResult;
                                       GetBltStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult;
                                       GetCaps: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps ): HResult;
                                       GetClipper: Function( idd: IDirectDrawSurface; Var lplpDDClipper: IDirectDrawClipper ): HResult;
                                       GetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult;
                                       GetDC: Function( idd: IDirectDrawSurface; Var lphDC: HDC ): HResult;
                                       GetFlipStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult;
                                       GetOverlayPosition: Function( idd: IDirectDrawSurface; Var lplX, lplY: LongInt ): HResult;
                                       GetPalette: Function( idd: IDirectDrawSurface; Var lplpDDPalette: IDirectDrawPalette ): HResult;
                                       GetPixelFormat: Function( idd: IDirectDrawSurface; Var lpDDPixelFormat: TDDPixelFormat ): HResult;
                                       GetSurfaceDesc: Function( idd: IDirectDrawSurface; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                       Initialize: Function( idd: IDirectDrawSurface; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                       IsLost: Function( idd: IDirectDrawSurface ): HResult;
                                       Lock: Function( idd: IDirectDrawSurface; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult;
                                       ReleaseDC: Function( idd: IDirectDrawSurface; My_hDC: HDC ): HResult;
                                       _Restore: Function( idd: IDirectDrawSurface ): HResult;
                                       SetClipper: Function( idd: IDirectDrawSurface; lpDDClipper: IDirectDrawClipper ): HResult;
                                       SetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult;
                                       SetOverlayPosition: Function( idd: IDirectDrawSurface; lX, lY: LongInt ): HResult;
                                       SetPalette: Function( idd: IDirectDrawSurface; lpDDPalette: IDirectDrawPalette ): HResult;
                                       Unlock: Function( idd: IDirectDrawSurface; lpSurfaceData: Pointer ): HResult;
                                       UpdateOverlay: Function( idd: IDirectDrawSurface; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult;
                                       UpdateOverlayDisplay: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult;
                                       UpdateOverlayZOrder: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSReference: IDirectDrawSurface ): HResult;
                                      {&StdCall-}
                                      {$Else}
                                      {$IfDef FreePascal}
                                       QueryInterface: Function( idd: IDirectDrawSurface; Const IID: TGUID; Var obj ): HResult; StdCall;
                                       AddRef: Function( idd: IDirectDrawSurface ): LongInt; StdCall;
                                       Release: Function( idd: IDirectDrawSurface ): LongInt; StdCall;
                                       AddAttachedSurface: Function( idd: IDirectDrawSurface; lpDDSAttachedSurface: IDirectDrawSurface ): HResult; StdCall;
                                       AddOverlayDirtyRect: Function( idd: IDirectDrawSurface; Const lpRect: TRect ): HResult; StdCall;
                                       Blt: Function( idd: IDirectDrawSurface; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                       BltBatch: Function( idd: IDirectDrawSurface; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                       BltFast: Function( idd: IDirectDrawSurface; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                       DeleteAttachedSurface: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface ): HResult; StdCall;
                                       EnumAttachedSurfaces: Function( idd: IDirectDrawSurface; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                       EnumOverlayZOrders: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                       Flip: Function( idd: IDirectDrawSurface; lpDDSurfaceTargetOverride: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       GetAttachedSurface: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface ): HResult; StdCall;
                                       GetBltStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       GetCaps: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps ): HResult; StdCall;
                                       GetClipper: Function( idd: IDirectDrawSurface; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                       GetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                       GetDC: Function( idd: IDirectDrawSurface; Var lphDC: HDC ): HResult; StdCall;
                                       GetFlipStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       GetOverlayPosition: Function( idd: IDirectDrawSurface; Var lplX, lplY: LongInt ): HResult; StdCall;
                                       GetPalette: Function( idd: IDirectDrawSurface; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                       GetPixelFormat: Function( idd: IDirectDrawSurface; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                       GetSurfaceDesc: Function( idd: IDirectDrawSurface; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                       Initialize: Function( idd: IDirectDrawSurface; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                       IsLost: Function( idd: IDirectDrawSurface ): HResult; StdCall;
                                       Lock: Function( idd: IDirectDrawSurface; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                       ReleaseDC: Function( idd: IDirectDrawSurface; My_hDC: HDC ): HResult; StdCall;
                                       _Restore: Function( idd: IDirectDrawSurface ): HResult; StdCall;
                                       SetClipper: Function( idd: IDirectDrawSurface; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                       SetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                       SetOverlayPosition: Function( idd: IDirectDrawSurface; lX, lY: LongInt ): HResult; StdCall;
                                       SetPalette: Function( idd: IDirectDrawSurface; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                       Unlock: Function( idd: IDirectDrawSurface; lpSurfaceData: Pointer ): HResult; StdCall;
                                       UpdateOverlay: Function( idd: IDirectDrawSurface; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                       UpdateOverlayDisplay: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       UpdateOverlayZOrder: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSReference: IDirectDrawSurface ): HResult; StdCall;
                                      {$Else}
                                      {$IfDef Delphi}
                                       QueryInterface: Function( idd: IDirectDrawSurface; Const IID: TGUID; Var obj ): HResult; StdCall;
                                       AddRef: Function( idd: IDirectDrawSurface ): LongInt; StdCall;
                                       Release: Function( idd: IDirectDrawSurface ): LongInt; StdCall;
                                       AddAttachedSurface: Function( idd: IDirectDrawSurface; lpDDSAttachedSurface: IDirectDrawSurface ): HResult; StdCall;
                                       AddOverlayDirtyRect: Function( idd: IDirectDrawSurface; Const lpRect: TRect ): HResult; StdCall;
                                       Blt: Function( idd: IDirectDrawSurface; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                       BltBatch: Function( idd: IDirectDrawSurface; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                       BltFast: Function( idd: IDirectDrawSurface; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                       DeleteAttachedSurface: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface ): HResult; StdCall;
                                       EnumAttachedSurfaces: Function( idd: IDirectDrawSurface; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                       EnumOverlayZOrders: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                       Flip: Function( idd: IDirectDrawSurface; lpDDSurfaceTargetOverride: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       GetAttachedSurface: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface ): HResult; StdCall;
                                       GetBltStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       GetCaps: Function( idd: IDirectDrawSurface; Var lpDDSCaps: TDDSCaps ): HResult; StdCall;
                                       GetClipper: Function( idd: IDirectDrawSurface; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                       GetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                       GetDC: Function( idd: IDirectDrawSurface; Var lphDC: HDC ): HResult; StdCall;
                                       GetFlipStatus: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       GetOverlayPosition: Function( idd: IDirectDrawSurface; Var lplX, lplY: LongInt ): HResult; StdCall;
                                       GetPalette: Function( idd: IDirectDrawSurface; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                       GetPixelFormat: Function( idd: IDirectDrawSurface; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                       GetSurfaceDesc: Function( idd: IDirectDrawSurface; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                       Initialize: Function( idd: IDirectDrawSurface; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                       IsLost: Function( idd: IDirectDrawSurface ): HResult; StdCall;
                                       Lock: Function( idd: IDirectDrawSurface; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                       ReleaseDC: Function( idd: IDirectDrawSurface; My_hDC: HDC ): HResult; StdCall;
                                       _Restore: Function( idd: IDirectDrawSurface ): HResult; StdCall;
                                       SetClipper: Function( idd: IDirectDrawSurface; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                       SetColorKey: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                       SetOverlayPosition: Function( idd: IDirectDrawSurface; lX, lY: LongInt ): HResult; StdCall;
                                       SetPalette: Function( idd: IDirectDrawSurface; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                       Unlock: Function( idd: IDirectDrawSurface; lpSurfaceData: Pointer ): HResult; StdCall;
                                       UpdateOverlay: Function( idd: IDirectDrawSurface; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                       UpdateOverlayDisplay: Function( idd: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                       UpdateOverlayZOrder: Function( idd: IDirectDrawSurface; dwFlags: DWord; lpDDSReference: IDirectDrawSurface ): HResult; StdCall;
                                      {$Else}
                                       Not yet implemented.
                                      {$EndIf} {D}
                                      {$EndIf} {FP}
                                      {$EndIf} {VP}
                                      {$EndIf} {SP}
                                     End;

     { IDirectDrawSurface2 and related interfaces }
      IDirectDrawSurface2_Interface = ^IDirectDrawSurface2_Structure;
      IDirectDrawSurface2_Structure = packed Record
                                       { IDirectDrawSurface2 methods }
                                       {$IfDef SpeedPascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface2; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                        AddRef: Function( idd: IDirectDrawSurface2 ): LongInt; APIEntry;
                                        Release: Function( idd: IDirectDrawSurface2 ): LongInt; APIEntry;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface2; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult; APIEntry;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface2; Const lpRect: TRect ): HResult; APIEntry;
                                        Blt: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; APIEntry;
                                        BltBatch: Function( idd: IDirectDrawSurface2; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; APIEntry;
                                        BltFast: Function( idd: IDirectDrawSurface2; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwTrans: DWord ): HResult; APIEntry;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult; APIEntry;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface2; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                        Flip: Function( idd: IDirectDrawSurface2; lpDDSurfaceTargetOverride: IDirectDrawSurface2; dwFlags: DWord ): HResult; APIEntry;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface2 ): HResult; APIEntry;
                                        GetBltStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; APIEntry;
                                        GetCaps: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps ): HResult; APIEntry;
                                        GetClipper: Function( idd: IDirectDrawSurface2; Var lplpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        GetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; APIEntry;
                                        GetDC: Function( idd: IDirectDrawSurface2; Var lphDC: HDC ): HResult; APIEntry;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; APIEntry;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface2; Var lplX, lplY: LongInt ): HResult; APIEntry;
                                        GetPalette: Function( idd: IDirectDrawSurface2; Var lplpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface2; Var lpDDPixelFormat: TDDPixelFormat ): HResult; APIEntry;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                        Initialize: Function( idd: IDirectDrawSurface2; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                        IsLost: Function( idd: IDirectDrawSurface2 ): HResult; APIEntry;
                                        Lock: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                        ReleaseDC: Function( idd: IDirectDrawSurface2; My_hDC: HDC ): HResult; APIEntry;
                                        _Restore: Function( idd: IDirectDrawSurface2 ): HResult; APIEntry;
                                        SetClipper: Function( idd: IDirectDrawSurface2; lpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        SetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; APIEntry;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface2; lX, lY: LongInt ): HResult; APIEntry;
                                        SetPalette: Function( idd: IDirectDrawSurface2; lpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        Unlock: Function( idd: IDirectDrawSurface2; lpSurfaceData: Pointer ): HResult; APIEntry;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface2; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface2; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; APIEntry;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; APIEntry;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSReference: IDirectDrawSurface2 ): HResult; APIEntry;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface2; Var lplpDD: IDirectDraw ): HResult; APIEntry;
                                        PageLock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; APIEntry;
                                        PageUnlock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; APIEntry;
                                       {$Else}
                                       {$IfDef VirtualPascal}
                                       {&StdCall+}
                                        QueryInterface: Function( idd: IDirectDrawSurface2; Const IID: TGUID; Var obj ): HResult;
                                        AddRef: Function( idd: IDirectDrawSurface2 ): LongInt;
                                        Release: Function( idd: IDirectDrawSurface2 ): LongInt;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface2; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface2; Const lpRect: TRect ): HResult;
                                        Blt: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult;
                                        BltBatch: Function( idd: IDirectDrawSurface2; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult;
                                        BltFast: Function( idd: IDirectDrawSurface2; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwTrans: DWord ): HResult;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface2; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult;
                                        Flip: Function( idd: IDirectDrawSurface2; lpDDSurfaceTargetOverride: IDirectDrawSurface2; dwFlags: DWord ): HResult;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface2 ): HResult;
                                        GetBltStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult;
                                        GetCaps: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps ): HResult;
                                        GetClipper: Function( idd: IDirectDrawSurface2; Var lplpDDClipper: IDirectDrawClipper ): HResult;
                                        GetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult;
                                        GetDC: Function( idd: IDirectDrawSurface2; Var lphDC: HDC ): HResult;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface2; Var lplX, lplY: LongInt ): HResult;
                                        GetPalette: Function( idd: IDirectDrawSurface2; Var lplpDDPalette: IDirectDrawPalette ): HResult;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface2; Var lpDDPixelFormat: TDDPixelFormat ): HResult;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                        Initialize: Function( idd: IDirectDrawSurface2; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                        IsLost: Function( idd: IDirectDrawSurface2 ): HResult;
                                        Lock: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult;
                                        ReleaseDC: Function( idd: IDirectDrawSurface2; My_hDC: HDC ): HResult;
                                        _Restore: Function( idd: IDirectDrawSurface2 ): HResult;
                                        SetClipper: Function( idd: IDirectDrawSurface2; lpDDClipper: IDirectDrawClipper ): HResult;
                                        SetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface2; lX, lY: LongInt ): HResult;
                                        SetPalette: Function( idd: IDirectDrawSurface2; lpDDPalette: IDirectDrawPalette ): HResult;
                                        Unlock: Function( idd: IDirectDrawSurface2; lpSurfaceData: Pointer ): HResult;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface2; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface2; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSReference: IDirectDrawSurface2 ): HResult;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface2; Var lplpDD: IDirectDraw ): HResult;
                                        PageLock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult;
                                        PageUnlock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult;
                                       {&StdCall-}
                                       {$Else}
                                       {$IfDef FreePascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface2; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface2 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface2 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface2; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface2; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface2; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface2; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface2; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface2; lpDDSurfaceTargetOverride: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface2 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface2; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface2; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface2; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface2; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface2; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface2; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface2 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface2; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface2 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface2; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface2; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface2; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface2; lpSurfaceData: Pointer ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface2; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface2; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSReference: IDirectDrawSurface2 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface2; Var lplpDD: IDirectDraw ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                       {$Else}
                                       {$IfDef Delphi}
                                        QueryInterface: Function( idd: IDirectDrawSurface2; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface2 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface2 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface2; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface2; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface2; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface2; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface2; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface2 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface2; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface2; lpDDSurfaceTargetOverride: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface2 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface2; Var lpDDSCaps: TDDSCaps ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface2; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface2; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface2; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface2; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface2; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface2; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface2; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface2 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface2; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface2; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface2 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface2; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface2; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface2; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface2; lpSurfaceData: Pointer ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface2; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface2; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface2; dwFlags: DWord; lpDDSReference: IDirectDrawSurface2 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface2; Var lplpDD: IDirectDraw ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface2; dwFlags: DWord ): HResult; StdCall;
                                       {$Else}
                                        Not yet implemented.
                                       {$EndIf} {D}
                                       {$EndIf} {FP}
                                       {$EndIf} {VP}
                                       {$EndIf} {SP}
                                      End;

     { IDirectDrawSurface3 and related interfaces }
      IDirectDrawSurface3_Interface = ^IDirectDrawSurface3_Structure;
      IDirectDrawSurface3_Structure = packed Record
                                       { IDirectDrawSurface3 methods }
                                       {$IfDef SpeedPascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface3; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                        AddRef: Function( idd: IDirectDrawSurface3 ): LongInt; APIEntry;
                                        Release: Function( idd: IDirectDrawSurface3 ): LongInt; APIEntry;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface3; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult; APIEntry;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface3; Const lpRect: TRect ): HResult; APIEntry;
                                        Blt: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; APIEntry;
                                        BltBatch: Function( idd: IDirectDrawSurface3; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; APIEntry;
                                        BltFast: Function( idd: IDirectDrawSurface3; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwTrans: DWord ): HResult; APIEntry;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult; APIEntry;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface3; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; APIEntry;
                                        Flip: Function( idd: IDirectDrawSurface3; lpDDSurfaceTargetOverride: IDirectDrawSurface3; dwFlags: DWord ): HResult; APIEntry;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface3 ): HResult; APIEntry;
                                        GetBltStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; APIEntry;
                                        GetCaps: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps ): HResult; APIEntry;
                                        GetClipper: Function( idd: IDirectDrawSurface3; Var lplpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        GetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; APIEntry;
                                        GetDC: Function( idd: IDirectDrawSurface3; Var lphDC: HDC ): HResult; APIEntry;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; APIEntry;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface3; Var lplX, lplY: LongInt ): HResult; APIEntry;
                                        GetPalette: Function( idd: IDirectDrawSurface3; Var lplpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface3; Var lpDDPixelFormat: TDDPixelFormat ): HResult; APIEntry;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface3; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                        Initialize: Function( idd: IDirectDrawSurface3; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; APIEntry;
                                        IsLost: Function( idd: IDirectDrawSurface3 ): HResult; APIEntry;
                                        Lock: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                        ReleaseDC: Function( idd: IDirectDrawSurface3; My_hDC: HDC ): HResult; APIEntry;
                                        _Restore: Function( idd: IDirectDrawSurface3 ): HResult; APIEntry;
                                        SetClipper: Function( idd: IDirectDrawSurface3; lpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        SetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; APIEntry;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface3; lX, lY: LongInt ): HResult; APIEntry;
                                        SetPalette: Function( idd: IDirectDrawSurface3; lpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        Unlock: Function( idd: IDirectDrawSurface3; lpSurfaceData: Pointer ): HResult; APIEntry;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface3; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface3; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; APIEntry;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; APIEntry;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSReference: IDirectDrawSurface3 ): HResult; APIEntry;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface3; Var lplpDD: IDirectDraw ): HResult; APIEntry;
                                        PageLock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; APIEntry;
                                        PageUnlock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; APIEntry;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface3; Const lpddsd: TDDSurfaceDesc; dwFlags: DWord ): HResult; APIEntry;
                                       {$Else}
                                       {$IfDef VirtualPascal}
                                       {&StdCall+}
                                        QueryInterface: Function( idd: IDirectDrawSurface3; Const IID: TGUID; Var obj ): HResult;
                                        AddRef: Function( idd: IDirectDrawSurface3 ): LongInt;
                                        Release: Function( idd: IDirectDrawSurface3 ): LongInt;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface3; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface3; Const lpRect: TRect ): HResult;
                                        Blt: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult;
                                        BltBatch: Function( idd: IDirectDrawSurface3; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult;
                                        BltFast: Function( idd: IDirectDrawSurface3; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwTrans: DWord ): HResult;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface3; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult;
                                        Flip: Function( idd: IDirectDrawSurface3; lpDDSurfaceTargetOverride: IDirectDrawSurface3; dwFlags: DWord ): HResult;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface3 ): HResult;
                                        GetBltStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult;
                                        GetCaps: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps ): HResult;
                                        GetClipper: Function( idd: IDirectDrawSurface3; Var lplpDDClipper: IDirectDrawClipper ): HResult;
                                        GetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult;
                                        GetDC: Function( idd: IDirectDrawSurface3; Var lphDC: HDC ): HResult;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface3; Var lplX, lplY: LongInt ): HResult;
                                        GetPalette: Function( idd: IDirectDrawSurface3; Var lplpDDPalette: IDirectDrawPalette ): HResult;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface3; Var lpDDPixelFormat: TDDPixelFormat ): HResult;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface3; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                        Initialize: Function( idd: IDirectDrawSurface3; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult;
                                        IsLost: Function( idd: IDirectDrawSurface3 ): HResult;
                                        Lock: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult;
                                        ReleaseDC: Function( idd: IDirectDrawSurface3; My_hDC: HDC ): HResult;
                                        _Restore: Function( idd: IDirectDrawSurface3 ): HResult;
                                        SetClipper: Function( idd: IDirectDrawSurface3; lpDDClipper: IDirectDrawClipper ): HResult;
                                        SetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface3; lX, lY: LongInt ): HResult;
                                        SetPalette: Function( idd: IDirectDrawSurface3; lpDDPalette: IDirectDrawPalette ): HResult;
                                        Unlock: Function( idd: IDirectDrawSurface3; lpSurfaceData: Pointer ): HResult;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface3; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface3; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSReference: IDirectDrawSurface3 ): HResult;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface3; Var lplpDD: IDirectDraw ): HResult;
                                        PageLock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult;
                                        PageUnlock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface3; Const lpddsd: TDDSurfaceDesc; dwFlags: DWord ): HResult;
                                       {&StdCall-}
                                       {$Else}
                                       {$IfDef FreePascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface3; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface3 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface3 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface3; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface3; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface3; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface3; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface3; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface3; lpDDSurfaceTargetOverride: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface3 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface3; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface3; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface3; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface3; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface3; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface3; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface3; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface3 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface3; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface3 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface3; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface3; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface3; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface3; lpSurfaceData: Pointer ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface3; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface3; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSReference: IDirectDrawSurface3 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface3; Var lplpDD: IDirectDraw ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface3; Const lpddsd: TDDSurfaceDesc; dwFlags: DWord ): HResult; StdCall;
                                       {$Else}
                                       {$IfDef Delphi}
                                        QueryInterface: Function( idd: IDirectDrawSurface3; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface3 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface3 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface3; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface3; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface3; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface3; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface3; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface3 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface3; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface3; lpDDSurfaceTargetOverride: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps; Var lplpDDAttachedSurface: IDirectDrawSurface3 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface3; Var lpDDSCaps: TDDSCaps ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface3; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface3; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface3; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface3; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface3; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface3; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface3; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface3 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface3; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface3; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface3 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface3; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface3; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface3; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface3; lpSurfaceData: Pointer ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface3; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface3; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface3; dwFlags: DWord; lpDDSReference: IDirectDrawSurface3 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface3; Var lplpDD: IDirectDraw ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface3; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface3; Const lpddsd: TDDSurfaceDesc; dwFlags: DWord ): HResult; StdCall;
                                       {$Else}
                                        Not yet implemented.
                                       {$EndIf} {D}
                                       {$EndIf} {FP}
                                       {$EndIf} {VP}
                                       {$EndIf} {SP}
                                      End;

     { IDirectDrawSurface4 and related interfaces }
      IDirectDrawSurface4_Interface = ^IDirectDrawSurface4_Structure;
      IDirectDrawSurface4_Structure = packed Record
                                       { IDirectDrawSurface4 methods }
                                       {$IfDef SpeedPascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface4; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                        AddRef: Function( idd: IDirectDrawSurface4 ): LongInt; APIEntry;
                                        Release: Function( idd: IDirectDrawSurface4 ): LongInt; APIEntry;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface4; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult; APIEntry;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface4; Const lpRect: TRect ): HResult; APIEntry;
                                        Blt: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; APIEntry;
                                        BltBatch: Function( idd: IDirectDrawSurface4; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; APIEntry;
                                        BltFast: Function( idd: IDirectDrawSurface4; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwTrans: DWord ): HResult; APIEntry;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult; APIEntry;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface4; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback2 ): HResult; APIEntry;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback2 ): HResult; APIEntry;
                                        Flip: Function( idd: IDirectDrawSurface4; lpDDSurfaceTargetOverride: IDirectDrawSurface4; dwFlags: DWord ): HResult; APIEntry;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface4; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface4 ): HResult; APIEntry;
                                        GetBltStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; APIEntry;
                                        GetCaps: Function( idd: IDirectDrawSurface4; Var lpDDSCaps: TDDSCaps2 ): HResult; APIEntry;
                                        GetClipper: Function( idd: IDirectDrawSurface4; Var lplpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        GetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; APIEntry;
                                        GetDC: Function( idd: IDirectDrawSurface4; Var lphDC: HDC ): HResult; APIEntry;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; APIEntry;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface4; Var lplX, lplY: LongInt ): HResult; APIEntry;
                                        GetPalette: Function( idd: IDirectDrawSurface4; Var lplpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface4; Var lpDDPixelFormat: TDDPixelFormat ): HResult; APIEntry;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; APIEntry;
                                        Initialize: Function( idd: IDirectDrawSurface4; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; APIEntry;
                                        IsLost: Function( idd: IDirectDrawSurface4 ): HResult; APIEntry;
                                        Lock: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                        ReleaseDC: Function( idd: IDirectDrawSurface4; My_hDC: HDC ): HResult; APIEntry;
                                        _Restore: Function( idd: IDirectDrawSurface4 ): HResult; APIEntry;
                                        SetClipper: Function( idd: IDirectDrawSurface4; lpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        SetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; APIEntry;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface4; lX, lY: LongInt ): HResult; APIEntry;
                                        SetPalette: Function( idd: IDirectDrawSurface4; lpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        Unlock: Function( idd: IDirectDrawSurface4; lpRect: PRect ): HResult; APIEntry;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface4; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface4; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; APIEntry;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; APIEntry;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSReference: IDirectDrawSurface4 ): HResult; APIEntry;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface4; Var lplpDD: IUnknown ): HResult; APIEntry;
                                        PageLock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; APIEntry;
                                        PageUnlock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; APIEntry;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface4; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult; APIEntry;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult; APIEntry;
                                        GetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult; APIEntry;
                                        FreePrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID ): HResult; APIEntry;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface4; Var lpValue: DWord ): HResult; APIEntry;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface4 ): HResult; APIEntry;
                                       {$Else}
                                       {$IfDef VirtualPascal}
                                       {&StdCall+}
                                        QueryInterface: Function( idd: IDirectDrawSurface4; Const IID: TGUID; Var obj ): HResult;
                                        AddRef: Function( idd: IDirectDrawSurface4 ): LongInt;
                                        Release: Function( idd: IDirectDrawSurface4 ): LongInt;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface4; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface4; Const lpRect: TRect ): HResult;
                                        Blt: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult;
                                        BltBatch: Function( idd: IDirectDrawSurface4; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult;
                                        BltFast: Function( idd: IDirectDrawSurface4; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwTrans: DWord ): HResult;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface4; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback2 ): HResult;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback2 ): HResult;
                                        Flip: Function( idd: IDirectDrawSurface4; lpDDSurfaceTargetOverride: IDirectDrawSurface4; dwFlags: DWord ): HResult;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface4; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface4 ): HResult;
                                        GetBltStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult;
                                        GetCaps: Function( idd: IDirectDrawSurface4; Var lpDDSCaps: TDDSCaps2 ): HResult;
                                        GetClipper: Function( idd: IDirectDrawSurface4; Var lplpDDClipper: IDirectDrawClipper ): HResult;
                                        GetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult;
                                        GetDC: Function( idd: IDirectDrawSurface4; Var lphDC: HDC ): HResult;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface4; Var lplX, lplY: LongInt ): HResult;
                                        GetPalette: Function( idd: IDirectDrawSurface4; Var lplpDDPalette: IDirectDrawPalette ): HResult;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface4; Var lpDDPixelFormat: TDDPixelFormat ): HResult;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult;
                                        Initialize: Function( idd: IDirectDrawSurface4; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult;
                                        IsLost: Function( idd: IDirectDrawSurface4 ): HResult;
                                        Lock: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult;
                                        ReleaseDC: Function( idd: IDirectDrawSurface4; My_hDC: HDC ): HResult;
                                        _Restore: Function( idd: IDirectDrawSurface4 ): HResult;
                                        SetClipper: Function( idd: IDirectDrawSurface4; lpDDClipper: IDirectDrawClipper ): HResult;
                                        SetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface4; lX, lY: LongInt ): HResult;
                                        SetPalette: Function( idd: IDirectDrawSurface4; lpDDPalette: IDirectDrawPalette ): HResult;
                                        Unlock: Function( idd: IDirectDrawSurface4; lpRect: PRect ): HResult;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface4; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface4; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSReference: IDirectDrawSurface4 ): HResult;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface4; Var lplpDD: IUnknown ): HResult;
                                        PageLock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult;
                                        PageUnlock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface4; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult;
                                        GetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult;
                                        FreePrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID ): HResult;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface4; Var lpValue: DWord ): HResult;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface4 ): HResult;
                                       {&StdCall-}
                                       {$Else}
                                       {$IfDef FreePascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface4; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface4 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface4 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface4; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface4; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface4; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface4; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface4; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback2 ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback2 ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface4; lpDDSurfaceTargetOverride: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface4; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface4; Var lpDDSCaps: TDDSCaps2 ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface4; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface4; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface4; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface4; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface4; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface4; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface4 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface4; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface4 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface4; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface4; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface4; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface4; lpRect: PRect ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface4; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface4; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSReference: IDirectDrawSurface4 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface4; Var lplpDD: IUnknown ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface4; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult; StdCall;
                                        GetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult; StdCall;
                                        FreePrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID ): HResult; StdCall;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface4; Var lpValue: DWord ): HResult; StdCall;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface4 ): HResult; StdCall;
                                       {$Else}
                                       {$IfDef Delphi}
                                        QueryInterface: Function( idd: IDirectDrawSurface4; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface4 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface4 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface4; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface4; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface4; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface4; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface4; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface4; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback2 ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback2 ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface4; lpDDSurfaceTargetOverride: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface4; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface4 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface4; Var lpDDSCaps: TDDSCaps2 ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface4; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface4; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface4; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface4; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface4; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface4; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface4; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface4 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface4; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface4; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface4 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface4; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface4; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface4; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface4; lpRect: PRect ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface4; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface4; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface4; dwFlags: DWord; lpDDSReference: IDirectDrawSurface4 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface4; Var lplpDD: IUnknown ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface4; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface4; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult; StdCall;
                                        GetPrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult; StdCall;
                                        FreePrivateData: Function( idd: IDirectDrawSurface4; Const guidTag: TGUID ): HResult; StdCall;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface4; Var lpValue: DWord ): HResult; StdCall;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface4 ): HResult; StdCall;
                                       {$Else}
                                        Not yet implemented.
                                       {$EndIf} {D}
                                       {$EndIf} {FP}
                                       {$EndIf} {VP}
                                       {$EndIf} {SP}
                                      End;

     { IDirectDrawSurface7 and related interfaces }
      IDirectDrawSurface7_Interface = ^IDirectDrawSurface7_Structure;
      IDirectDrawSurface7_Structure = packed Record
                                       { IDirectDrawSurface7 methods }
                                       {$IfDef SpeedPascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface7; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                        AddRef: Function( idd: IDirectDrawSurface7 ): LongInt; APIEntry;
                                        Release: Function( idd: IDirectDrawSurface7 ): LongInt; APIEntry;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface7; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult; APIEntry;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface7; Const lpRect: TRect ): HResult; APIEntry;
                                        Blt: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; APIEntry;
                                        BltBatch: Function( idd: IDirectDrawSurface7; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; APIEntry;
                                        BltFast: Function( idd: IDirectDrawSurface7; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwTrans: DWord ): HResult; APIEntry;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult; APIEntry;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface7; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback7 ): HResult; APIEntry;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback7 ): HResult; APIEntry;
                                        Flip: Function( idd: IDirectDrawSurface7; lpDDSurfaceTargetOverride: IDirectDrawSurface7; dwFlags: DWord ): HResult; APIEntry;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface7; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface7 ): HResult; APIEntry;
                                        GetBltStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; APIEntry;
                                        GetCaps: Function( idd: IDirectDrawSurface7; Var lpDDSCaps: TDDSCaps2 ): HResult; APIEntry;
                                        GetClipper: Function( idd: IDirectDrawSurface7; Var lplpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        GetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; APIEntry;
                                        GetDC: Function( idd: IDirectDrawSurface7; Var lphDC: HDC ): HResult; APIEntry;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; APIEntry;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface7; Var lplX, lplY: LongInt ): HResult; APIEntry;
                                        GetPalette: Function( idd: IDirectDrawSurface7; Var lplpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface7; Var lpDDPixelFormat: TDDPixelFormat ): HResult; APIEntry;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; APIEntry;
                                        Initialize: Function( idd: IDirectDrawSurface7; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; APIEntry;
                                        IsLost: Function( idd: IDirectDrawSurface7 ): HResult; APIEntry;
                                        Lock: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult; APIEntry;
                                        ReleaseDC: Function( idd: IDirectDrawSurface7; My_hDC: HDC ): HResult; APIEntry;
                                        _Restore: Function( idd: IDirectDrawSurface7 ): HResult; APIEntry;
                                        SetClipper: Function( idd: IDirectDrawSurface7; lpDDClipper: IDirectDrawClipper ): HResult; APIEntry;
                                        SetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; APIEntry;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface7; lX, lY: LongInt ): HResult; APIEntry;
                                        SetPalette: Function( idd: IDirectDrawSurface7; lpDDPalette: IDirectDrawPalette ): HResult; APIEntry;
                                        Unlock: Function( idd: IDirectDrawSurface7; lpRect: PRect ): HResult; APIEntry;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface7; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface7; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; APIEntry;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; APIEntry;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSReference: IDirectDrawSurface7 ): HResult; APIEntry;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface7; Var lplpDD: IUnknown ): HResult; APIEntry;
                                        PageLock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; APIEntry;
                                        PageUnlock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; APIEntry;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface7; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult; APIEntry;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult; APIEntry;
                                        GetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult; APIEntry;
                                        FreePrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID ): HResult; APIEntry;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface7; Var lpValue: DWord ): HResult; APIEntry;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface7 ): HResult; APIEntry;
                                       { Added in the v7 interface }
                                        SetPriority: Function( idd: IDirectDrawSurface7; dwPriority: DWord ): HResult; APIEntry;
                                        GetPriority: Function( idd: IDirectDrawSurface7; Var lpdwPriority: DWord ): HResult; APIEntry;
                                        SetLOD: Function( idd: IDirectDrawSurface7; dwMaxLOD: DWord ): HResult; APIEntry;
                                        GetLOD: Function( idd: IDirectDrawSurface7; Var lpdwMaxLOD: DWord ): HResult; APIEntry;
                                       {$Else}
                                       {$IfDef VirtualPascal}
                                       {&StdCall+}
                                        QueryInterface: Function( idd: IDirectDrawSurface7; Const IID: TGUID; Var obj ): HResult;
                                        AddRef: Function( idd: IDirectDrawSurface7 ): LongInt;
                                        Release: Function( idd: IDirectDrawSurface7 ): LongInt;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface7; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface7; Const lpRect: TRect ): HResult;
                                        Blt: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult;
                                        BltBatch: Function( idd: IDirectDrawSurface7; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult;
                                        BltFast: Function( idd: IDirectDrawSurface7; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwTrans: DWord ): HResult;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface7; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback7 ): HResult;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback7 ): HResult;
                                        Flip: Function( idd: IDirectDrawSurface7; lpDDSurfaceTargetOverride: IDirectDrawSurface7; dwFlags: DWord ): HResult;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface7; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface7 ): HResult;
                                        GetBltStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult;
                                        GetCaps: Function( idd: IDirectDrawSurface7; Var lpDDSCaps: TDDSCaps2 ): HResult;
                                        GetClipper: Function( idd: IDirectDrawSurface7; Var lplpDDClipper: IDirectDrawClipper ): HResult;
                                        GetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult;
                                        GetDC: Function( idd: IDirectDrawSurface7; Var lphDC: HDC ): HResult;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface7; Var lplX, lplY: LongInt ): HResult;
                                        GetPalette: Function( idd: IDirectDrawSurface7; Var lplpDDPalette: IDirectDrawPalette ): HResult;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface7; Var lpDDPixelFormat: TDDPixelFormat ): HResult;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult;
                                        Initialize: Function( idd: IDirectDrawSurface7; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult;
                                        IsLost: Function( idd: IDirectDrawSurface7 ): HResult;
                                        Lock: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult;
                                        ReleaseDC: Function( idd: IDirectDrawSurface7; My_hDC: HDC ): HResult;
                                        _Restore: Function( idd: IDirectDrawSurface7 ): HResult;
                                        SetClipper: Function( idd: IDirectDrawSurface7; lpDDClipper: IDirectDrawClipper ): HResult;
                                        SetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface7; lX, lY: LongInt ): HResult;
                                        SetPalette: Function( idd: IDirectDrawSurface7; lpDDPalette: IDirectDrawPalette ): HResult;
                                        Unlock: Function( idd: IDirectDrawSurface7; lpRect: PRect ): HResult;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface7; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface7; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSReference: IDirectDrawSurface7 ): HResult;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface7; Var lplpDD: IUnknown ): HResult;
                                        PageLock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult;
                                        PageUnlock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface7; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult;
                                        GetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult;
                                        FreePrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID ): HResult;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface7; Var lpValue: DWord ): HResult;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface7 ): HResult;
                                       { Added in the v7 interface }
                                        SetPriority: Function( idd: IDirectDrawSurface7; dwPriority: DWord ): HResult;
                                        GetPriority: Function( idd: IDirectDrawSurface7; Var lpdwPriority: DWord ): HResult;
                                        SetLOD: Function( idd: IDirectDrawSurface7; dwMaxLOD: DWord ): HResult;
                                        GetLOD: Function( idd: IDirectDrawSurface7; Var lpdwMaxLOD: DWord ): HResult;
                                       {&StdCall-}
                                       {$Else}
                                       {$IfDef FreePascal}
                                        QueryInterface: Function( idd: IDirectDrawSurface7; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface7 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface7 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface7; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface7; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface7; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface7; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface7; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback7 ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback7 ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface7; lpDDSurfaceTargetOverride: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface7; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface7; Var lpDDSCaps: TDDSCaps2 ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface7; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface7; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface7; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface7; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface7; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface7; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface7 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface7; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface7 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface7; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface7; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface7; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface7; lpRect: PRect ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface7; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface7; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSReference: IDirectDrawSurface7 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface7; Var lplpDD: IUnknown ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface7; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult; StdCall;
                                        GetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult; StdCall;
                                        FreePrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID ): HResult; StdCall;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface7; Var lpValue: DWord ): HResult; StdCall;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface7 ): HResult; StdCall;
                                       { Added in the v7 interface }
                                        SetPriority: Function( idd: IDirectDrawSurface7; dwPriority: DWord ): HResult; StdCall;
                                        GetPriority: Function( idd: IDirectDrawSurface7; Var lpdwPriority: DWord ): HResult; StdCall;
                                        SetLOD: Function( idd: IDirectDrawSurface7; dwMaxLOD: DWord ): HResult; StdCall;
                                        GetLOD: Function( idd: IDirectDrawSurface7; Var lpdwMaxLOD: DWord ): HResult; StdCall;
                                       {$Else}
                                       {$IfDef Delphi}
                                        QueryInterface: Function( idd: IDirectDrawSurface7; Const IID: TGUID; Var obj ): HResult; StdCall;
                                        AddRef: Function( idd: IDirectDrawSurface7 ): LongInt; StdCall;
                                        Release: Function( idd: IDirectDrawSurface7 ): LongInt; StdCall;
                                        AddAttachedSurface: Function( idd: IDirectDrawSurface7; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                        AddOverlayDirtyRect: Function( idd: IDirectDrawSurface7; Const lpRect: TRect ): HResult; StdCall;
                                        Blt: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwFlags: DWord; lpDDBltFx: PDDBltFx ): HResult; StdCall;
                                        BltBatch: Function( idd: IDirectDrawSurface7; Const lpDDBltBatch: TDDBltBatch; dwCount, dwFlags: DWord ): HResult; StdCall;
                                        BltFast: Function( idd: IDirectDrawSurface7; dwX, dwY: DWord; lpDDSrcSurface: IDirectDrawSurface7; lpSrcRect: PRect; dwTrans: DWord ): HResult; StdCall;
                                        DeleteAttachedSurface: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSAttachedSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                        EnumAttachedSurfaces: Function( idd: IDirectDrawSurface7; lpContext: Pointer; lpEnumSurfacesCallback: TDDEnumSurfacesCallback7 ): HResult; StdCall;
                                        EnumOverlayZOrders: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpContext: Pointer; lpfnCallback: TDDEnumSurfacesCallback7 ): HResult; StdCall;
                                        Flip: Function( idd: IDirectDrawSurface7; lpDDSurfaceTargetOverride: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        GetAttachedSurface: Function( idd: IDirectDrawSurface7; Const lpDDSCaps: TDDSCaps2; Var lplpDDAttachedSurface: IDirectDrawSurface7 ): HResult; StdCall;
                                        GetBltStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        GetCaps: Function( idd: IDirectDrawSurface7; Var lpDDSCaps: TDDSCaps2 ): HResult; StdCall;
                                        GetClipper: Function( idd: IDirectDrawSurface7; Var lplpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        GetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; Var lpDDColorKey: TDDColorKey ): HResult; StdCall;
                                        GetDC: Function( idd: IDirectDrawSurface7; Var lphDC: HDC ): HResult; StdCall;
                                        GetFlipStatus: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        GetOverlayPosition: Function( idd: IDirectDrawSurface7; Var lplX, lplY: LongInt ): HResult; StdCall;
                                        GetPalette: Function( idd: IDirectDrawSurface7; Var lplpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        GetPixelFormat: Function( idd: IDirectDrawSurface7; Var lpDDPixelFormat: TDDPixelFormat ): HResult; StdCall;
                                        GetSurfaceDesc: Function( idd: IDirectDrawSurface7; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        Initialize: Function( idd: IDirectDrawSurface7; lpDD: IDirectDraw; Var lpDDSurfaceDesc: TDDSurfaceDesc2 ): HResult; StdCall;
                                        IsLost: Function( idd: IDirectDrawSurface7 ): HResult; StdCall;
                                        Lock: Function( idd: IDirectDrawSurface7; lpDestRect: PRect; Var lpDDSurfaceDesc: TDDSurfaceDesc2; dwFlags: DWord; hEvent: THandle ): HResult; StdCall;
                                        ReleaseDC: Function( idd: IDirectDrawSurface7; My_hDC: HDC ): HResult; StdCall;
                                        _Restore: Function( idd: IDirectDrawSurface7 ): HResult; StdCall;
                                        SetClipper: Function( idd: IDirectDrawSurface7; lpDDClipper: IDirectDrawClipper ): HResult; StdCall;
                                        SetColorKey: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDColorKey: PDDColorKey ): HResult; StdCall;
                                        SetOverlayPosition: Function( idd: IDirectDrawSurface7; lX, lY: LongInt ): HResult; StdCall;
                                        SetPalette: Function( idd: IDirectDrawSurface7; lpDDPalette: IDirectDrawPalette ): HResult; StdCall;
                                        Unlock: Function( idd: IDirectDrawSurface7; lpRect: PRect ): HResult; StdCall;
                                        UpdateOverlay: Function( idd: IDirectDrawSurface7; lpSrcRect: PRect; lpDDDestSurface: IDirectDrawSurface7; lpDestRect: PRect; dwFlags: DWord; lpDDOverlayFx: PDDOverlayFx ): HResult; StdCall;
                                        UpdateOverlayDisplay: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        UpdateOverlayZOrder: Function( idd: IDirectDrawSurface7; dwFlags: DWord; lpDDSReference: IDirectDrawSurface7 ): HResult; StdCall;
                                       { Added in the v2 interface }
                                        GetDDInterface: Function( idd: IDirectDrawSurface7; Var lplpDD: IUnknown ): HResult; StdCall;
                                        PageLock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                        PageUnlock: Function( idd: IDirectDrawSurface7; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v3 interface }
                                        SetSurfaceDesc: Function( idd: IDirectDrawSurface7; Const lpddsd2: TDDSurfaceDesc2; dwFlags: DWord ): HResult; StdCall;
                                       { Added in the v4 interface }
                                        SetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpData: Pointer; cbSize, dwFlags: DWord ): HResult; StdCall;
                                        GetPrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID; lpBuffer: Pointer; Var lpcbBufferSize: DWord ): HResult; StdCall;
                                        FreePrivateData: Function( idd: IDirectDrawSurface7; Const guidTag: TGUID ): HResult; StdCall;
                                        GetUniquenessValue: Function( idd: IDirectDrawSurface7; Var lpValue: DWord ): HResult; StdCall;
                                        ChangeUniquenessValue: Function( idd: IDirectDrawSurface7 ): HResult; StdCall;
                                       { Added in the v7 interface }
                                        SetPriority: Function( idd: IDirectDrawSurface7; dwPriority: DWord ): HResult; StdCall;
                                        GetPriority: Function( idd: IDirectDrawSurface7; Var lpdwPriority: DWord ): HResult; StdCall;
                                        SetLOD: Function( idd: IDirectDrawSurface7; dwMaxLOD: DWord ): HResult; StdCall;
                                        GetLOD: Function( idd: IDirectDrawSurface7; Var lpdwMaxLOD: DWord ): HResult; StdCall;
                                       {$Else}
                                        Not yet implemented.
                                       {$EndIf} {D}
                                       {$EndIf} {FP}
                                       {$EndIf} {VP}
                                       {$EndIf} {SP}
                                      End;

      IDirectDrawColorControl_Interface = ^IDirectDrawColorControl_Structure;
      IDirectDrawColorControl_Structure = packed Record
                                           { IDirectDrawColorControl methods }
                                           {$IfDef SpeedPascal}
                                            QueryInterface: Function( idd: IDirectDrawColorControl; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                            AddRef: Function( idd: IDirectDrawColorControl ): LongInt; APIEntry;
                                            Release: Function( idd: IDirectDrawColorControl ): Longint; APIEntry;
                                            GetColorControls: Function( idd: IDirectDrawColorControl; Var lpColorControl: TDDColorControl ): HResult; APIEntry;
                                            SetColorControls: Function( idd: IDirectDrawColorControl; Const lpColorControl: TDDColorControl ): HResult; APIEntry;
                                           {$Else}
                                           {$IfDef VirtualPascal}
                                           {&StdCall+}
                                            QueryInterface: Function( idd: IDirectDrawColorControl; Const IID: TGUID; Var obj ): HResult;
                                            AddRef: Function( idd: IDirectDrawColorControl ): LongInt;
                                            Release: Function( idd: IDirectDrawColorControl ): Longint;
                                            GetColorControls: Function( idd: IDirectDrawColorControl; Var lpColorControl: TDDColorControl ): HResult;
                                            SetColorControls: Function( idd: IDirectDrawColorControl; Const lpColorControl: TDDColorControl ): HResult;
                                           {&StdCall-}
                                           {$Else}
                                           {$IfDef FreePascal}
                                            QueryInterface: Function( idd: IDirectDrawColorControl; Const IID: TGUID; Var obj ): HResult; StdCall;
                                            AddRef: Function( idd: IDirectDrawColorControl ): LongInt; StdCall;
                                            Release: Function( idd: IDirectDrawColorControl ): Longint; StdCall;
                                            GetColorControls: Function( idd: IDirectDrawColorControl; Var lpColorControl: TDDColorControl ): HResult; StdCall;
                                            SetColorControls: Function( idd: IDirectDrawColorControl; Const lpColorControl: TDDColorControl ): HResult; StdCall;
                                           {$Else}
                                           {$IfDef Delphi}
                                            QueryInterface: Function( idd: IDirectDrawColorControl; Const IID: TGUID; Var obj ): HResult; StdCall;
                                            AddRef: Function( idd: IDirectDrawColorControl ): LongInt; StdCall;
                                            Release: Function( idd: IDirectDrawColorControl ): Longint; StdCall;
                                            GetColorControls: Function( idd: IDirectDrawColorControl; Var lpColorControl: TDDColorControl ): HResult; StdCall;
                                            SetColorControls: Function( idd: IDirectDrawColorControl; Const lpColorControl: TDDColorControl ): HResult; StdCall;
                                           {$Else}
                                            Not yet implemented.
                                           {$EndIf} {D}
                                           {$EndIf} {FP}
                                           {$EndIf} {VP}
                                           {$EndIf} {SP}
                                          End;

     { IDirectDrawGammaControl }
      IDirectDrawGammaControl_Interface = ^IDirectDrawGammaControl_Structure;
      IDirectDrawGammaControl_Structure = packed Record
                                           { IDirectDrawGammaControl methods }
                                           {$IfDef SpeedPascal}
                                            QueryInterface: Function( idd: IDirectDrawGammaControl; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                            AddRef: Function( idd: IDirectDrawGammaControl ): LongInt; APIEntry;
                                            Release: Function( idd: IDirectDrawGammaControl ): LongInt; APIEntry;
                                            GetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Var lpRampData: TDDGammaRamp ): HResult; APIEntry;
                                            SetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Const lpRampData: TDDGammaRamp ): HResult; APIEntry;
                                           {$Else}
                                           {$IfDef VirtualPascal}
                                           {&StdCall+}
                                            QueryInterface: Function( idd: IDirectDrawGammaControl; Const IID: TGUID; Var obj ): HResult;
                                            AddRef: Function( idd: IDirectDrawGammaControl ): LongInt;
                                            Release: Function( idd: IDirectDrawGammaControl ): LongInt;
                                            GetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Var lpRampData: TDDGammaRamp ): HResult;
                                            SetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Const lpRampData: TDDGammaRamp ): HResult;
                                           {&StdCall-}
                                           {$Else}
                                           {$IfDef FreePascal}
                                            QueryInterface: Function( idd: IDirectDrawGammaControl; Const IID: TGUID; Var obj ): HResult; StdCall;
                                            AddRef: Function( idd: IDirectDrawGammaControl ): LongInt; StdCall;
                                            Release: Function( idd: IDirectDrawGammaControl ): LongInt; StdCall;
                                            GetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Var lpRampData: TDDGammaRamp ): HResult; StdCall;
                                            SetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Const lpRampData: TDDGammaRamp ): HResult; StdCall;
                                           {$Else}
                                           {$IfDef Delphi}
                                            QueryInterface: Function( idd: IDirectDrawGammaControl; Const IID: TGUID; Var obj ): HResult; StdCall;
                                            AddRef: Function( idd: IDirectDrawGammaControl ): LongInt; StdCall;
                                            Release: Function( idd: IDirectDrawGammaControl ): LongInt; StdCall;
                                            GetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Var lpRampData: TDDGammaRamp ): HResult; StdCall;
                                            SetGammaRamp: Function( idd: IDirectDrawGammaControl; dwFlags: DWord; Const lpRampData: TDDGammaRamp ): HResult; StdCall;
                                           {$Else}
                                            Not yet implemented.
                                           {$EndIf} {D}
                                           {$EndIf} {FP}
                                           {$EndIf} {VP}
                                           {$EndIf} {SP}
                                          End;

    Const
      IID_IDirectDraw: TGUID = ( D1:$6C14DB80; D2:$A733; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );
      IID_IDirectDraw2: TGUID = ( D1:$B3A6F3E0; D2:$2B43; D3:$11CF; D4:( $A2, $DE, $0, $AA, $0, $B9, $33, $56 ) );
      IID_IDirectDraw4: TGUID = ( D1:$9c59509a; D2:$39bd; D3:$11d1; D4:( $8c, $4a, $0, $c0, $4f, $d9, $30, $c5 ) );
      IID_IDirectDraw7: TGUID = ( D1:$15e65ec0; D2:$3b9c; D3:$11d2; D4:( $b9, $2f, $0, $60, $97, $97, $ea, $5b ) );
      IID_IDirectDrawPalette: TGUID = ( D1:$6C14DB84; D2:$A733; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );
      IID_IDirectDrawClipper: TGUID = ( D1:$6C14DB85; D2:$A733; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );
      IID_IDirectDrawSurface: TGUID = ( D1:$6C14DB81; D2:$A733; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );
      IID_IDirectDrawSurface2: TGUID = ( D1:$57805885; D2:$6eec; D3:$11cf; D4:( $94, $41, $a8, $23, $03, $c1, $0e, $27 ) );
      IID_IDirectDrawSurface3: TGUID = ( D1:$DA044E00; D2:$69B2; D3:$11D0; D4:( $A1, $D5, $0, $AA, $0, $B8, $DF, $BB ) );
      IID_IDirectDrawSurface4: TGUID = ( D1:$0B2B8630; D2:$AD35; D3:$11D0; D4:( $8E, $A6, $0, $60, $97, $97, $EA, $5B ) );
      IID_IDirectDrawSurface7: TGUID = ( D1:$06675a80; D2:$3b9b; D3:$11d2; D4:( $b9, $2f, $0, $60, $97, $97, $ea, $5b ) );
      IID_IDirectDrawColorControl: TGUID = ( D1:$4B9F0EE0; D2:$0D7E; D3:$11D0; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
      IID_IDirectDrawGammaControl: TGUID = ( D1:$69C11C3E; D2:$B46B; D3:$11D1; D4:( $AD, $7A, $0, $C0, $4F, $C2, $9B, $4E ) );

    Const
     { ddsCaps field is valid }
      DDSD_Caps = $01;  { default }

     { dwHeight field is valid }
      DDSD_Height = $02;

     { dwWidth field is valid }
      DDSD_Width = $04;

     { lPitch is valid }
      DDSD_Pitch = $08;

     { dwBackBufferCount is valid }
      DDSD_BackBufferCount = $20;

     { dwZBufferBitDepth is valid  (shouldnt be used in DDSurfaceDESC2) }
      DDSD_ZBufferBitDepth = $40;

     { dwAlphaBitDepth is valid }
      DDSD_AlphaBitDepth = $80;

     { lpSurface is valid }
      DDSD_LPSurface = $800;

     { ddpfPixelFormat is valid }
      DDSD_PixelFormat = $1000;

     { ddckCKDestOverlay is valid }
      DDSD_CkDestOverlay = $2000;

     { ddckCKDestBlt is valid }
      DDSD_CkDestBlt = $4000;

     { ddckCKSrcOverlay is valid }
      DDSD_CkSrcOverlay = $8000;

     { ddckCKSrcBlt is valid }
      DDSD_CkSrcBlt = $10000;

     { dwMipMapCount is valid }
      DDSD_MIPMapCount = $20000;

     { dwRefreshRate is valid }
      DDSD_RefreshRate = $40000;

     { dwLinearSize is valid }
      DDSD_LinearSize = $80000;

     { dwTextureStage is valid }
      DDSD_TextureStage = $100000;

     { All input fields are valid }
      DDSD_All = $1ff9ee;

     { guid field is valid }
      DDOSD_GUID = $1;

     { dwCompressionRatio field is valid }
      DDOSD_Compression_Ratio = $2;

     { ddSCaps field is valid }
      DDOSD_SCaps = $04;

     { ddOSCaps field is valid }
      DDOSD_OSCaps = $08;

     { All input fields are valid }
      DDOSD_All = $0f;

     { The surface's optimized pixelformat is compressed }
      DDOSDCaps_OptCompressed = $01;

     { The surface's optimized pixelformat is reordered }
      DDOSDCaps_OptReordered = $02;

     { The opt surface is a monolithic mipmap }
      DDOSDCaps_MonoLithicMIPMap = $04;
     { The valid Surf caps:
         DDSCaps_SystemMemory = $0800;
         DDSCaps_VideoMemory = $04000;
         DDSCaps_LocalVidMem = $10000000;
         DDSCaps_NonLocalVidMem = $20000000; }
      DDOSDCaps_ValidSCaps = $30004800;

     { The valid OptSurf caps }
      DDOSDCaps_ValidOSCaps = $07;

     { DDColorControl }
     { lBrightness field is valid }
      DDColor_Brightness = $01;

     { lContrast field is valid }
      DDColor_Contrast = $02;

     { lHue field is valid }
      DDColor_Hue = $04;

     { lSaturation field is valid }
      DDColor_Saturation = $08;

     { lSharpness field is valid }
      DDColor_Sharpness = $010;

     { lGamma field is valid }
      DDColor_Gamma = $020;

     { lColorEnable field is valid }
      DDColor_ColorEnable = $040;

(***************************************

  Direct Draw Capability Flags.

    These flags are used to describe the
    capabilities of a given Surface. All
    flags are bit flags.

***************************************)

(***************************************

  DirectDrawSurface Capability Flags.

***************************************)

     { This bit currently has no meaning }
      DDSCaps_Reserved1 = $01;

     { Indicates that this surface contains alpha-only information.
       (To determine if a surface is RGBA/YUVA, the pixel format must be
       interrogated.) }
      DDSCaps_Alpha = $02;

     { Indicates that this surface is a BackBuffer.  It is generally
       set by CreateSurface when the DDSCaps_Flip capability bit is set.
       It indicates that this surface is THE back buffer of a surface
       flipping structure.  DirectDraw supports N surfaces in a
       surface flipping structure.  Only the surface that immediately
       precedeces the DDSCaps_FrontBuffer has this capability bit set.
       The other surfaces are identified as back buffers by the presence
       of the DDSCaps_Flip capability, their attachment order, and the
       absence of the DDSCaps_FrontBuffer and DDSCaps_BackBuffer
       capabilities.  The bit is sent to CreateSurface when a standalone
       back buffer is being created.  This surface could be attached to
       a front buffer and/or back buffers to form a flipping surface
       structure after the CreateSurface call.  See AddAttachments for
       a detailed description of the behaviors in this case. }
      DDSCaps_BackBuffer = $04;

     { Indicates a complex surface structure is being described.  A
       complex surface structure results in the creation of more than
       one surface.  The additional surfaces are attached to the root
       surface.  The complex structure can only be destroyed by
       destroying the root. }
      DDSCaps_Complex = $08;

     { Indicates that this surface is a part of a surface flipping structure.
       When it is passed to CreateSurface the DDSCaps_FrontBuffer and
       DDSCAP_BackBuffer bits are not set.  They are set by CreateSurface
       on the resulting creations.  The dwBackBufferCount field in the
       TDDSurfaceDesc structure must be set to at least 1 in order for
       the CreateSurface call to succeed.  The DDSCaps_Complex capability
       must always be set with creating multiple surfaces through
       CreateSurface. }
      DDSCaps_Flip = $010;

     { Indicates that this surface is THE front buffer of a surface flipping
       structure.  It is generally set by CreateSurface when the DDSCaps_FLIP
       capability bit is set.  If this capability is sent to CreateSurface
       then a standalone front buffer is created.  This surface will not
       have the DDSCaps_FLIP capability.  It can be attached to other back
       buffers to form a flipping structure.  See AddAttachments for a
       detailed description of the behaviors in this case. }
      DDSCaps_FrontBuffer = $020;

     { Indicates that this surface is any offscreen surface that is not an
       overlay, texture, zbuffer, front buffer, back buffer, or alpha
       surface.  It is used to identify plain vanilla surfaces }
      DDSCaps_OffScreenPlain = $040;

     { Indicates that this surface is an overlay.  It may or may not be
       directly visible depending on whether or not it is currently being
       overlayed onto the primary surface.  DDSCaps_Visible can be used to
       determine whether or not it is being overlayed at the moment. }
      DDSCaps_Overlay = $080;

     { Indicates that unique DirectDrawPalette objects can be created and
       attached to this surface. }
      DDSCaps_Palette = $0100;

     { Indicates that this surface is the primary surface.  The primary
       surface represents what the user is seeing at the moment. }
      DDSCaps_PrimarySurface = $0200;

     { This flag used to be DDSCaps_PrimarySurfaceLeft, which is now
       obsolete. }
      DDSCaps_Reserved3 = $0400;

     { Indicates that this surface is the primary surface for the left eye.
       The primary surface for the left eye represents what the user is
       seeing at the moment with the users left eye.  When this surface is
       created the DDSCaps_PrimarySurface represents what the user is
       seeing with the users right eye. }
      DDSCaps_PrimarySurfaceLeft = DDSCaps_Reserved3;

     { Indicates that this surface memory was allocated in system memory }
      DDSCaps_SystemMemory = $0800;

     { Indicates that this surface can be used as a 3D texture.  It does
       not indicate whether or not the surface is being used for that
       purpose. }
      DDSCaps_Texture = $01000;

     { Indicates that a surface may be a destination for 3D rendering.  This
       bit must be set in order to query for a Direct3D Device Interface
       from this surface. }
      DDSCaps_3DDevice = $02000;

     { Indicates that this surface exists in video memory. }
      DDSCaps_VideoMemory = $04000;

     { Indicates that changes made to this surface are immediately visible.
       It is always set for the primary surface and is set for overlays
       while they are being overlayed and texture maps while they are
       being textured. }
      DDSCaps_Visible = $08000;

     { Indicates that only writes are permitted to the surface.  Read
       accesses from the surface may or may not generate a protection
       fault, but the results of a read from this surface will not be
       meaningful.  Read Only. }
      DDSCaps_WriteOnly = $010000;

     { Indicates that this surface is a z buffer. A z buffer does not
       contain displayable information.  Instead it contains bit depth
       information that is used to determine which pixels are visible
       and which are obscured. }
      DDSCaps_ZBuffer = $020000;

     { Indicates surface will have a DC associated long term }
      DDSCaps_OwnDC = $040000;

     { Indicates surface should be able to receive live video }
      DDSCaps_LiveVideo = $080000;

     { Indicates surface should be able to have a stream decompressed
       to it by the hardware. }
      DDSCaps_HWCodeC = $0100000;

     { Surface is a ModeX surface. }
      DDSCaps_ModeX = $0200000;

     { Indicates surface is one level of a mip-map. This surface will
       be attached to other DDSCaps_MIPMap surfaces to form the mip-map.
       This can be done explicitly, by creating a number of surfaces and
       attaching them with AddAttachedSurface or by implicitly by
       CreateSurface.  If this bit is set then DDSCaps_Texture must also
       be set. }
      DDSCaps_MIPMap = $0400000;

     { This bit is reserved. It should not be specified. }
      DDSCaps_Reserved2 = $0800000;

     { Indicates that memory for the surface is not allocated until the
       surface is loaded (via the Direct3D texture Load() function). }
      DDSCaps_AllocOnLoad = $04000000;

     { Indicates that the surface will recieve data from a video port. }
      DDSCaps_VideoPort = $08000000;

     { Indicates that a video memory surface is resident in true, local
       video memory rather than non-local video memory. If this flag is
       specified then so must DDSCaps_VideoMemory. This flag is mutually
       exclusive with DDSCaps_NonLocalVidMem. }
      DDSCaps_LocalVidMem = $10000000;

     { Indicates that a video memory surface is resident in non-local
       video memory rather than true, local video memory. If this flag
       is specified then so must DDSCaps_VideoMemory. This flag is
       mutually exclusive with DDSCaps_LocalVidMem. }
      DDSCaps_NonLocalVidMem = $20000000;

     { Indicates that this surface is a standard VGA mode surface, and
       not a ModeX surface. (This flag will never be set in combination
       with the DDSCaps_ModeX flag). }
      DDSCaps_StandardVGAMode = $40000000;

     { Indicates that this surface will be an optimized surface. This
       flag is currently only valid in conjunction with the
       DDSCaps_Texture flag. The surface will be created without any
       underlying video memory until loaded. }
      DDSCaps_Optimized = $80000000;

     { Indicates that this surface will receive data from a video port
       using the de-interlacing hardware.  This allows the driver to
       allocate memory for any extra buffers that may be required.  The
       DDSCaps_VideoPort and DDSCaps_Overlay flags must also be set. }
      DDSCaps2_HardwareDeinterlace = $02;

     { Indicates to the driver that this surface will be locked very
       frequently (for procedural textures, dynamic lightmaps, etc).
       Surfaces with this cap set must also have DDSCaps_Texture. This
       cap cannot be used with DDSCaps2_HintStatic and DDSCaps2_Opaque. }
      DDSCaps2_HintDynamic = $04;

     { Indicates to the driver that this surface can be re-ordered/retiled
       on load. This operation will not change the size of the texture.
       It is relatively fast and symmetrical, since the application may
       lock these bits (although it will take a performance hit when
       doing so). Surfaces with this cap set must also have
       DDSCaps_Texture. This cap cannot be used with DDSCaps2_HintDynamic
       and DDSCaps2_Opaque. }
      DDSCaps2_HintStatic = $08;

     { Indicates that the client would like this texture surface to be
       managed by the DirectDraw/Direct3D runtime. Surfaces with this
       cap set must also have DDSCaps_Texture and DDSCaps_SystemMemory. }
      DDSCaps2_TextureManage = $010;

     { These bits are reserved for internal use }
      DDSCaps2_Reserved1 = $020;
      DDSCaps2_Reserved2 = $040;

     { Indicates to the driver that this surface will never be locked
       again. The driver is free to optimize this surface via retiling
       and actual compression.  All calls to Lock() or Blts from this
       surface will fail. Surfaces with this cap set must also have
       DDSCaps_Texture. This cap cannot be used with DDSCaps2_HintDynamic
       and DDSCaps2_HintStatic. }
      DDSCaps2_Opaque = $080;

     { Applications should set this bit at CreateSurface time to indicate
       that they intend to use antialiasing. Only valid if DDSCaps_3DDevice
       is also set. }
      DDSCaps2_HintAntiAliasing = $0100;

     { This flag is used at CreateSurface time to indicate that this set
       of surfaces is a cubic environment map }
      DDSCaps2_CubeMap = $0200;

     { These flags preform two functions:
       - At CreateSurface time, they define which of the six cube faces
         are required by the application.
       - After creation, each face in the CubeMap will have exactly one
         of these bits set. }
      DDSCaps2_CubeMap_PositiveX = $0400;
      DDSCaps2_CubeMap_NegativeX = $0800;
      DDSCaps2_CubeMap_PositiveY = $01000;
      DDSCaps2_CubeMap_NegativeY = $02000;
      DDSCaps2_CubeMap_PositiveZ = $04000;
      DDSCaps2_CubeMap_NegativeZ = $08000;

     { This macro may be used to specify all faces of a cube map at
       CreateSurface time }
      DDSCaps2_CubeMap_AllFaces = DDSCaps2_CubeMap_PositiveX or
                                  DDSCaps2_CubeMap_NegativeX or
                                  DDSCaps2_CubeMap_PositiveY or
                                  DDSCaps2_CubeMap_NegativeY or
                                  DDSCaps2_CubeMap_PositiveZ or
                                  DDSCaps2_CubeMap_NegativeZ;

     { This flag is an additional flag which is present on mipmap
       sublevels from DX7 onwards It enables easier use of
       GetAttachedSurface rather than EnumAttachedSurfaces for surface
       constructs such as Cube Maps, wherein there are more than one
       mipmap surface attached to the root surface.
       This caps bit is ignored by CreateSurface }
      DDSCaps2_MIPMapSubLevel = $010000;

     { This flag indicates that the texture should be managed by D3D only }
      DDSCaps2_D3DTextureManage = $020000;

     { This flag indicates that the managed surface can be safely lost }
      DDSCaps2_DoNotPersist = $040000;

     { indicates that this surface is part of a stereo flipping chain }
      DDSCaps2_StereoSurfaceLeft = $080000;

(***************************************

  DirectDraw Driver Capability Flags.

***************************************)

     { Display hardware has 3D acceleration. }
      DDCaps_3D = $01;

     { Indicates that DirectDraw will support only dest rectangles that
       are aligned on DirectDrawCaps.dwAlignBoundaryDest boundaries of
       the surface, respectively.  Read Only. }
      DDCaps_AlignBoundaryDest = $02;

     { Indicates that DirectDraw will support only source rectangles
       whose sizes in Bytes are DirectDrawCaps.dwAlignSizeDest multiples,
       respectively.  Read Only. }
      DDCaps_AlignSizeDest = $04;

     { Indicates that DirectDraw will support only source rectangles that
       are aligned on DirectDrawCaps.dwAlignBoundarySrc boundaries of
       the surface, respectively. Read Only. }
      DDCaps_AlignBoundarySrc = $08;

     { Indicates that DirectDraw will support only source rectangles
       whose sizes in Bytes are DirectDrawCaps.dwAlignSizeSrc multiples,
       respectively.  Read Only. }
      DDCaps_AlignSizeSrc = $010;

     { Indicates that DirectDraw will create video memory surfaces that
       have a stride alignment equal to DirectDrawCaps.dwAlignStride.
       Read Only. }
      DDCaps_AlignStride = $020;

     { Display hardware is capable of blt operations. }
      DDCaps_Blt = $040;

     { Display hardware is capable of asynchronous blt operations. }
      DDCaps_BltQueue = $080;

     { Display hardware is capable of color space conversions during the
       blt operation. }
      DDCaps_BltFourCC = $0100;

     { Display hardware is capable of stretching during blt operations. }
      DDCaps_BltStretch = $0200;

     { Display hardware is shared with GDI. }
      DDCaps_GDI = $0400;

     { Display hardware can overlay. }
      DDCaps_Overlay = $0800;

     { Set if display hardware supports overlays but can not clip them. }
      DDCaps_OverlayCantClip = $01000;

     { Indicates that overlay hardware is capable of color space
       conversions during the overlay operation. }
      DDCaps_OverlayFourCC = $02000;

     { Indicates that stretching can be done by the overlay hardware. }
      DDCaps_OverlayStretch = $04000;

     { Indicates that unique DirectDrawPalettes can be created for
       DirectDrawSurfaces other than the primary surface. }
      DDCaps_Palette = $08000;

     { Indicates that palette changes can be syncd with the veritcal
       refresh. }
      DDCaps_PaletteVSync = $010000;

     { Display hardware can return the current scan line. }
      DDCaps_ReadScanLine = $020000;

     { Display hardware has stereo vision capabilities.
       DDSCaps_PrimarySurfaceLeft can be created. }
      DDCaps_StereoView = $040000;

     { Display hardware is capable of generating a vertical blank
       interrupt. }
      DDCaps_VBI = $080000;

     { Supports the use of z buffers with blt operations. }
      DDCaps_ZBlts = $0100000;

     { Supports Z Ordering of overlays. }
      DDCaps_ZOverlays = $0200000;

     { Supports color key }
      DDCaps_ColorKey = $0400000;

     { Supports alpha surfaces }
      DDCaps_Alpha = $0800000;

     { colorkey is hardware assisted(DDCaps_ColorKey will also be set) }
      DDCaps_ColorKeyHWAssist = $01000000;

     { no hardware support at all }
      DDCaps_NoHardware = $02000000;

     { Display hardware is capable of color fill with blitter }
      DDCaps_BltColorFill = $04000000;

     { Display hardware is bank switched, and potentially very slow at
       random access to VRAM. }
      DDCaps_BankSwitched = $08000000;

     { Display hardware is capable of depth filling Z-buffers with blitter }
      DDCaps_BltDepthFill = $10000000;

     { Display hardware is capable of clipping while bltting. }
      DDCaps_CanClip = $20000000;

     { Display hardware is capable of clipping while stretch bltting. }
      DDCaps_CanClipStretched = $40000000;

     { Display hardware is capable of bltting to or from system memory }
      DDCaps_CanBltSysMem = $80000000;

(***************************************

  More DirectDraw driver capability flags. (dwCaps2)

***************************************)

     { Display hardware is certified }
      DDCaps2_Certified = $01;

     { Driver cannot interleave 2D operations (lock and blt) to surfaces
       with Direct3D rendering operations between calls to BeginScene()
       and EndScene() }
      DDCaps2_No2DDuring3DScene = $02;

     { Display hardware contains a video port }
      DDCaps2_VideoPort = $04;

     { The overlay can be automatically flipped according to the video
       port VSyncs, providing automatic doubled buffered display of
       video port data using an overlay }
      DDCaps2_AutoFlipOverlay = $08;

     { Overlay can display each field of interlaced data individually
       while it is interleaved in memory without causing jittery artifacts. }
      DDCaps2_CanBOBInterleaved = $010;

     { Overlay can display each field of interlaced data individually
       while it is not interleaved in memory without causing jittery
       artifacts. }
      DDCaps2_CanBOBNonInterleaved = $020;

     { The overlay surface contains color controls (brightness,
       sharpness, etc.) }
      DDCaps2_ColorControlOverlay = $040;

     { The primary surface contains color controls (gamma, etc.) }
      DDCaps2_ColorControlPrimary = $080;

     { RGBZ -> RGB supported for 16:16 RGB:Z }
      DDCaps2_CanDropZ16Bit = $0100;

     { Driver supports non-local video memory. }
      DDCaps2_NonLocalVidMem = $0200;

     { Dirver supports non-local video memory but has different
       capabilities for non-local video memory surfaces. If this bit
       is set then so must DDCaps2_NonLocalVidMem. }
      DDCaps2_NonLocalVidMemCaps = $0400;

     { Driver neither requires nor prefers surfaces to be pagelocked
       when performing blts involving system memory surfaces }
      DDCaps2_NoPageLockRequired = $0800;

     { Driver can create surfaces which are wider than the primary surface }
      DDCaps2_WideSurfaces = $01000;

     { Driver supports bob without using a video port by handling the
       DDFlip_Odd and DDFlip_Even flags specified in Flip. }
      DDCaps2_CanFlipOddEven = $02000;

     { Driver supports bob using hardware }
      DDCaps2_CanBOBHardware = $04000;

     { Driver supports bltting any FourCC surface to another surface of
       the same FourCC }
      DDCaps2_CopyFourCC = $08000;

     { Driver supports loadable gamma ramps for the primary surface }
      DDCaps2_PrimaryGamma = $020000;

     { Driver can render in windowed mode. }
      DDCaps2_CanRenderWindowed = $080000;

     { A calibrator is available to adjust the gamma ramp according to
       the physical display properties so that the result will be
       identical on all calibrated systems. }
      DDCaps2_CanCalibrateGamma = $0100000;

     { Indicates that the driver will respond to DDFlip_Internal flags }
      DDCaps2_FlipInternal = $0200000;

     { Indicates that the driver will respond to DDFlip_NoVSync }
      DDCaps2_FlipNoVSync = $0400000;

     { Driver supports management of video memory, if this flag is ON,
       driver manages the texture if requested with DDSCaps2_TextureManage
       or DirectX manages the texture if this flag is OFF and surface has
       DDSCaps2_TextureManage on }
      DDCaps2_CanManageTexture = $0800000;

     { The Direct3D texture manager uses this cap to decide whether to
       put managed surfaces in non-local video memory. If the cap is set,
       the texture manager will put managed surfaces in non-local vidmem.
       Drivers that cannot texture from local vidmem SHOULD NOT set this
       cap. }
      DDCaps2_TexManInNonLocalVidMem = $01000000;

     { Indicates that the driver supports DX7 type of stereo in at least
       one mode (which may not necessarily be the current mode).
       Applications should use IDirectDraw7(or higher)::EnumDisplayModes
       and check the DDSurfaceDesc.ddsCaps.dwCaps2 field for the presence
       of DDSCaps2_StereoSurfaceLeft to check if a particular mode
       supports stereo. The application can also use IDirectDraw7(or
       higher)::GetDisplayMode to check the current mode. }
      DDCaps2_Stereo = $02000000;

     { This caps bit is intended for internal DirectDraw use.
        -It is only valid if DDCaps2_NonLocalVidMemCaps is set.
        -If this bit is set, then DDCaps_CanBltSysMem MUST be set by
         the driver (and all the associated system memory blt caps
         must be correct).
        -It implies that the system->video blt caps in DDCaps also
         apply to system to nonlocal blts. I.E. the dwSVBCaps,
         dwSVBCKeyCaps, dwSVBFxCaps and dwSVBRops members of
         DDCaps (DDCORECaps) are filled in correctly.
        -Any blt from system to nonlocal memory that matches these
         caps bits will be passed to the driver.
       NOTE: This is intended to enable the driver itself to do
         efficient reordering of textures. This is NOT meant to imply
         that hardware can write into AGP memory.
       This operation is not currently supported. }
      DDCaps2_SysToNonLocal_As_SysTtLocal = $04000000;

(***************************************

  DirectDraw Fx Alpha capability flags.

***************************************)

     { Supports alpha blending around the edge of a source color
       keyed surface. For Blt. }
      DDFxAlphaCaps_BltAlphaEdgeBlend = $01;

     { Supports alpha information in the pixel format.  The bit depth
       of alpha information in the pixel format can be 1,2,4, or 8.
       The alpha value becomes more opaque as the alpha value increases.
       (0 is transparent.) For Blt. }
      DDFxAlphaCaps_BltAlphaPixels = $02;

     { Supports alpha information in the pixel format.  The bit depth
       of alpha information in the pixel format can be 1,2,4, or 8.
       The alpha value becomes more transparent as the alpha value
       increases.  (0 is opaque.) This flag can only be set if
       DDCaps_Alpha is set. For Blt. }
      DDFxAlphaCaps_BltAlphaPixelsNeg = $04;

     { Supports alpha only surfaces.  The bit depth of an alpha only
       surface can be 1,2,4, or 8.  The alpha value becomes more
       opaque as the alpha value increases. (0 is transparent.) For Blt. }
      DDFxAlphaCaps_BltAlphaSurfaces = $08;

     { The depth of the alpha channel data can range can be 1,2,4, or 8.
       The Neg suffix indicates that this alpha channel becomes more
       transparent as the alpha value increases. (0 is opaque.)  This
       flag can only be set if DDCaps_Alpha is set.  For Blt. }
      DDFxAlphaCaps_BltAlphaSurfacesNeg = $010;

     { Supports alpha blending around the edge of a source color keyed
       surface. For Overlays. }
      DDFxAlphaCaps_OverlayAlphaEdgeBlend = $020;

     { Supports alpha information in the pixel format.  The bit depth
       of alpha information in the pixel format can be 1,2,4, or 8.
       The alpha value becomes more opaque as the alpha value increases.
       (0 is transparent.) For Overlays. }
      DDFxAlphaCaps_OverlayAlphaPixels = $040;

     { Supports alpha information in the pixel format.  The bit depth of
       alpha information in the pixel format can be 1,2,4, or 8.  The
       alpha value becomes more transparent as the alpha value increases.
       (0 is opaque.) This flag can only be set if DDCaps_Alpha is set.
       For Overlays. }
      DDFxAlphaCaps_OverlayAlphaPixelsNeg = $080;

     { Supports alpha only surfaces.  The bit depth of an alpha only
       surface can be 1,2,4, or 8.  The alpha value becomes more opaque
       as the alpha value increases. (0 is transparent.) For Overlays. }
      DDFxAlphaCaps_OverlayAlphaSurfaces = $0100;

     { The depth of the alpha channel data can range can be 1,2,4, or 8.
       The Neg suffix indicates that this alpha channel becomes more
       transparent as the alpha value increases. (0 is opaque.)  This
       flag can only be set if DDCaps_Alpha is set. For Overlays. }
      DDFxAlphaCaps_OverlayAlphaSurfacesNeg = $0200;

(***************************************

  DirectDraw Fx capability flags.

***************************************)

     { Uses arithmetic operations to stretch and shrink surfaces during
       blt rather than pixel doubling techniques.  Along the Y axis. }
      DDFxCaps_BltArithStretchY = $020;

     { Uses arithmetic operations to stretch during blt rather than
       pixel doubling techniques.  Along the Y axis. Only works for x1,
       x2, etc. }
      DDFxCaps_BltArithStretchYN = $010;

     { Supports mirroring left to right in blt. }
      DDFxCaps_BltMirrorLeftRight = $040;

     { Supports mirroring top to bottom in blt. }
      DDFxCaps_BltMirrorUpDown = $080;

     { Supports arbitrary rotation for blts. }
      DDFxCaps_BltRotation = $0100;

     { Supports 90 degree rotations for blts. }
      DDFxCaps_BltRotation90 = $0200;

     { DirectDraw supports arbitrary shrinking of a surface along the
       x axis (horizontal direction) for blts. }
      DDFxCaps_BltShrinkX = $0400;

     { DirectDraw supports integer shrinking (1x,2x,) of a surface
       along the x axis (horizontal direction) for blts. }
      DDFxCaps_BltShrinkXN = $0800;

     { DirectDraw supports arbitrary shrinking of a surface along the
       y axis (horizontal direction) for blts. }
      DDFxCaps_BltShrinkY = $01000;

     { DirectDraw supports integer shrinking (1x,2x,) of a surface
       along the y axis (vertical direction) for blts. }
      DDFxCaps_BltShrinkYN = $02000;

     { DirectDraw supports arbitrary stretching of a surface along
       the x axis (horizontal direction) for blts. }
      DDFxCaps_BltStretchX = $04000;

     { DirectDraw supports integer stretching (1x,2x,) of a surface
       along the x axis (horizontal direction) for blts. }
      DDFxCaps_BltStretchXN = $08000;

     { DirectDraw supports arbitrary stretching of a surface along
       the y axis (horizontal direction) for blts. }
      DDFxCaps_BltStretchY = $010000;

     { DirectDraw supports integer stretching (1x,2x,) of a surface
       along the y axis (vertical direction) for blts. }
      DDFxCaps_BltStretchYN = $020000;

     { Uses arithmetic operations to stretch and shrink surfaces
       during overlay rather than pixel doubling techniques.  Along
       the Y axis for overlays. }
      DDFxCaps_OverlayArithStretchY = $040000;

     { Uses arithmetic operations to stretch surfaces during
       overlay rather than pixel doubling techniques.  Along the Y
       axis for overlays. Only works for x1, x2, etc. }
      DDFxCaps_OverlayArithStretchYN = $08;

     { DirectDraw supports arbitrary shrinking of a surface along
       the x axis (horizontal direction) for overlays. }
      DDFxCaps_OverlayShrinkX = $080000;

     { DirectDraw supports integer shrinking (1x,2x,) of a surface
       along the x axis (horizontal direction) for overlays. }
      DDFxCaps_OverlayShrinkXN = $0100000;

     { DirectDraw supports arbitrary shrinking of a surface along
       the y axis (horizontal direction) for overlays. }
      DDFxCaps_OverlayShrinkY = $0200000;

     { DirectDraw supports integer shrinking (1x,2x,) of a surface
       along the y axis (vertical direction) for overlays. }
      DDFxCaps_OverlayShrinkYN = $0400000;

     { DirectDraw supports arbitrary stretching of a surface along
       the x axis (horizontal direction) for overlays. }
      DDFxCaps_OverlayStretchX = $0800000;

     { DirectDraw supports integer stretching (1x,2x,) of a surface
       along the x axis (horizontal direction) for overlays. }
      DDFxCaps_OverlayStretchXN = $01000000;

     { DirectDraw supports arbitrary stretching of a surface along
       the y axis (horizontal direction) for overlays. }
      DDFxCaps_OverlayStretchY = $02000000;

     { DirectDraw supports integer stretching (1x,2x,) of a surface
       along the y axis (vertical direction) for overlays. }
      DDFxCaps_OverlayStretchYN = $04000000;

     { DirectDraw supports mirroring of overlays across the vertical
       axis }
      DDFxCaps_OverlayMirrorLeftRight = $08000000;

     { DirectDraw supports mirroring of overlays across the horizontal
       axis }
      DDFxCaps_OverlayMirrorUpDown = $10000000;

     { Driver can do alpha blending for blits. }
      DDFxCaps_BltAlpha = $01;

     { Driver can do geometric transformations (or warps) for blits. }
      DDFxCaps_BltTransform = $02;

     { Driver can do surface-reconstruction filtering for warped blits. }
      DDFxCaps_BltFilter = DDFxCaps_BltArithStretchY;

     { Driver can do alpha blending for overlays. }
      DDFxCaps_OverlayAlpha = $04;

     { Driver can do geometric transformations (or warps) for overlays. }
      DDFxCaps_OverlayTransform = $20000000;

     { Driver can do surface-reconstruction filtering for warped
       overlays. }
      DDFxCaps_OverlayFilter = DDFxCaps_OverlayArithStretchY;

(***************************************

  DirectDraw stereo view capabilities.

***************************************)

     { This flag used to be DDSVCaps_Enigma, which is now obsolete
       The stereo view is accomplished via enigma encoding. }
      DDSVCaps_Reserved1 = $01;
      DDSVCaps_Enigma = DDSVCaps_Reserved1;

     { This flag used to be DDSVCaps_Flicker, which is now obsolete
       The stereo view is accomplished via high frequency flickering. }
      DDSVCaps_Reserved2 = $02;
      DDSVCaps_Flicker = DDSVCaps_Reserved2;

     { This flag used to be DDSVCaps_RedBlue, which is now obsolete
       The stereo view is accomplished via red and blue filters applied
       to the left and right eyes.  All images must adapt their
       colorspaces for this process. }
      DDSVCaps_Reserved3 = $04;
      DDSVCaps_RedBlue = DDSVCaps_Reserved3;

     { This flag used to be DDSVCaps_Split, which is now obsolete
       The stereo view is accomplished with split screen technology. }
      DDSVCaps_Reserved4 = $08;
      DDSVCaps_Split = DDSVCaps_Reserved4;

     { The stereo view is accomplished with switching technology }
      DDSVCaps_StereoSequential = $010;

(***************************************

  DirectDrawPalette capabilities.

***************************************)

     { Index is 4 bits.  There are sixteen color entries in the
       palette table. }
      DDPCaps_4Bit = $01;

     { Index is onto a 8 bit color index.  This field is only valid
       with the DDPCaps_1Bit, DDPCaps_2Bit or DDPCaps_4Bit capability
       and the target surface is in 8bpp. Each color entry is one byte
       long and is an index into destination surface's 8bpp palette. }
      DDPCaps_8BitEntries = $02;

     { Index is 8 bits.  There are 256 color entries in the palette
       table. }
      DDPCaps_8Bit = $04;

     { Indicates that this DirectDrawPalette should use the palette
       color array passed into the lpDDColorArray parameter to
       initialize the DirectDrawPalette object.
       This flag is obsolete. DirectDraw always initializes the color
       array from the lpDDColorArray parameter. The definition remains
       for source-level compatibility. }
      DDPCaps_Initialize = $08;

     { This palette is the one attached to the primary surface.
       Changing this table has immediate effect on the display unless
       DDPSETPAL_VSync is specified and supported. }
      DDPCaps_PrimarySurface = $010;

     { This palette is the one attached to the primary surface left.
       Changing this table has immediate effect on the display for the
       left eye unless DDPSetPal_VSync is specified and supported. }
      DDPCaps_PrimarySurfaceLeft = $020;

     { This palette can have all 256 entries defined }
      DDPCaps_Allow256 = $040;

     { This palette can have modifications to it synced with the
       monitors refresh rate. }
      DDPCaps_VSync = $080;

     { Index is 1 bit.  There are two color entries in the palette
       table. }
      DDPCaps_1Bit = $0100;

     { Index is 2 bit.  There are four color entries in the palette
       table. }
      DDPCaps_2Bit = $0200;

     { The peFlags member of PaletteENTRY denotes an 8 bit alpha
       value }
      DDPCaps_Alpha = $0400;

(***************************************

  DirectDrawPalette SetEntry constants.

***************************************)

(***************************************

  DirectDrawPalette GetEntry constants.

***************************************)

{ 0 is the only legal value }

(***************************************

  DirectDrawSurface SetPalette constants.

***************************************)

     { The passed Pointer is an IUnknown ptr. The cbData argument to
       SetPrivateData must be set to sizeof( IUnknown^ ). DirectDraw will
       call AddRef through this Pointer and Release when the private
       data is destroyed. This includes when the surface or palette is
       destroyed before such private data is destroyed. }
      DDSPD_IUnknownPointer = $01;

     { Private data is only valid for the current state of the object,
       as determined by the uniqueness value. }
      DDSPD_Volatile = $02;

(***************************************

  DirectDrawSurface SetPalette constants.

***************************************)

(***************************************

  DirectDraw BitDepth Constants.

  NOTE:  These are only used to indicate
    supported bit depths.   These are
    flags only, they are not to be used
    as an actual bit depth.   The
    absolute numbers 1, 2, 4, 8, 16, 24
    and 32 are used to indicate actual
    bit depths in a surface or for
    changing the display mode.

***************************************)

     { 1 bit per pixel. }
      DDBD_1 = $04000;

     { 2 bits per pixel. }
      DDBD_2 = $02000;

     { 4 bits per pixel. }
      DDBD_4 = $01000;

     { 8 bits per pixel. }
      DDBD_8 = $0800;

     { 16 bits per pixel. }
      DDBD_16 = $0400;

     { 24 bits per pixel. }
      DDBD_24 = $0200;

     { 32 bits per pixel. }
      DDBD_32 = $0100;

(***************************************

  DirectDrawSurface set/get color key flags.

***************************************)

     { Set if the structure contains a color space.  Not set if the
       structure contains a single color key. }
      DDCKey_ColorSpace = $01;

     { Set if the structure specifies a color key or color space which
       is to be used as a destination color key for blt operations. }
      DDCKey_DestBlt = $02;

     { Set if the structure specifies a color key or color space which
       is to be used as a destination color key for overlay operations. }
      DDCKey_DestOverlay = $04;

     { Set if the structure specifies a color key or color space which
       is to be used as a source color key for blt operations. }
      DDCKey_SrcBlt = $08;

     { Set if the structure specifies a color key or color space which
       is to be used as a source color key for overlay operations. }
      DDCKey_SrcOverlay = $010;

(***************************************

  DirectDraw color key capability flags.

***************************************)

     { Supports transparent blting using a color key to identify the
       replaceable bits of the destination surface for RGB colors. }
      DDCKeyCaps_DestBlt = $01;

     { Supports transparent blting using a color space to identify the
       replaceable bits of the destination surface for RGB colors. }
      DDCKeyCaps_DestBltClrSpace = $02;

     { Supports transparent blting using a color space to identify the
       replaceable bits of the destination surface for YUV colors. }
      DDCKeyCaps_DestBltClrSpaceYUV = $04;

     { Supports transparent blting using a color key to identify the
       replaceable bits of the destination surface for YUV colors. }
      DDCKeyCaps_DestBltYUV = $08;

     { Supports overlaying using colorkeying of the replaceable bits
       of the surface being overlayed for RGB colors. }
      DDCKeyCaps_DestOverlay = $010;

     { Supports a color space as the color key for the destination for
       RGB colors. }
      DDCKeyCaps_DestOverlayClrSpace = $020;

     { Supports a color space as the color key for the destination for
       YUV colors. }
      DDCKeyCaps_DestOverlayClrSpaceYUV = $040;

     { Supports only one active destination color key value for visible
       overlay surfaces. }
      DDCKeyCaps_DestOverlayOneActive = $080;

     { Supports overlaying using colorkeying of the replaceable bits of
       the surface being overlayed for YUV colors. }
      DDCKeyCaps_DestOverlayYUV = $0100;

     { Supports transparent blting using the color key for the source
       with this surface for RGB colors. }
      DDCKeyCaps_SrcBlt = $0200;

     { Supports transparent blting using a color space for the source
       with this surface for RGB colors. }
      DDCKeyCaps_SrcBltClrSpace = $0400;

     { Supports transparent blting using a color space for the source
       with this surface for YUV colors. }
      DDCKeyCaps_SrcBltClrSpaceYUV = $0800;

     { Supports transparent blting using the color key for the source
       with this surface for YUV colors. }
      DDCKeyCaps_SrcBltYUV = $01000;

     { Supports overlays using the color key for the source with this
       overlay surface for RGB colors. }
      DDCKeyCaps_SrcOverlay = $02000;

     { Supports overlays using a color space as the source color key
       for the overlay surface for RGB colors. }
      DDCKeyCaps_SrcOverlayClrSpace = $04000;

     { Supports overlays using a color space as the source color key
       for the overlay surface for YUV colors. }
      DDCKeyCaps_SrcOverlayClrSpaceYUV = $08000;

     { Supports only one active source color key value for visible
       overlay surfaces. }
      DDCKeyCaps_SrcOverlayOneActive = $010000;

     { Supports overlays using the color key for the source with
       this overlay surface for YUV colors. }
      DDCKeyCaps_SrcOverlayYUV = $020000;

     { There are no bandwidth trade-offs for using colorkey with an
       overlay }
      DDCKeyCaps_NoCostOverlay = $040000;

(***************************************

  DirectDraw PixelFormat flags.

***************************************)

     { The surface has alpha channel information in the pixel format. }
      DDPF_AlphaPixels = $01;

     { The pixel format contains alpha only information }
      DDPF_Alpha = $02;

     { The FourCC code is valid. }
      DDPF_FourCC = $04;

     { The surface is 4-bit color i
     ndexed. }
      DDPF_PaletteIndexed4 = $08;
     { The surface is indexed into a palette which stores indices
       into the destination surface's 8-bit palette. }
      DDPF_PaletteIndexedTo8 = $010;

     { The surface is 8-bit color indexed. }
      DDPF_PaletteIndexed8 = $020;

     { The RGB data in the pixel format structure is valid. }
      DDPF_RGB = $040;

     { The surface will accept pixel data in the format specified
       and compress it during the write. }
      DDPF_Compressed = $080;

     { The surface will accept RGB data and translate it during
       the write to YUV data.  The format of the data to be written
       will be contained in the pixel format structure.  The DDPF_RGB
       flag will be set. }
      DDPF_RGBToYUV = $0100;

     { pixel format is YUV - YUV data in pixel format struct is valid }
      DDPF_YUV = $0200;

     { pixel format is a z buffer only surface }
      DDPF_ZBuffer = $0400;

     { The surface is 1-bit color indexed. }
      DDPF_PaletteIndexed1 = $0800;

     { The surface is 2-bit color indexed. }
      DDPF_PaletteIndexed2 = $01000;

     { The surface contains Z information in the pixels }
      DDPF_ZPixels = $02000;

     { The surface contains stencil information along with Z }
      DDPF_StencilBuffer = $04000;

     { Premultiplied alpha format -- the color components have been
       premultiplied by the alpha component. }
      DDPF_AlphaPreMult = $08000;

     { Luminance data in the pixel format is valid. Use this flag for
       luminance-only or luminance+alpha surfaces, the bit depth is then
       ddpf.dwLuminanceBitCount. }
      DDPF_Luminance = $020000;

     { Luminance data in the pixel format is valid. Use this flag when
       hanging luminance off bumpmap surfaces, the bit mask for the
       luminance portion of the pixel is then ddpf.dwBumpLuminanceBitMask }
      DDPF_BumpLuminance = $040000;

     { Bump map DUDV data in the pixel format is valid. }
      DDPF_BumpDUDV = $080000;

(***************************************

  DirectDraw callback flags.

***************************************)

(***************************************

  DirectDraw EnumSurfaces flags.

***************************************)

     { Enumerate all of the surfaces that meet the search criterion. }
      DDEnumSurfaces_All = $01;

     { A search hit is a surface that matches the surface description. }
      DDEnumSurfaces_Match = $02;

     { A search hit is a surface that does not match the surface
       description. }
      DDEnumSurfaces_NoMatch = $04;

     { Enumerate the first surface that can be created which meets the
       search criterion. }
      DDEnumSurfaces_CanBeCreated = $08;

     { Enumerate the surfaces that already exist that meet the search
       criterion. }
      DDEnumSurfaces_DoesExist = $010;

(***************************************

  DirectDraw SetDisplayMode flags.

***************************************)

     { The desired mode is a standard VGA mode }
      DDSDM_StandardVGAMode = $01;

(***************************************

  DirectDraw EnumDisplayModes flags.

***************************************)

     { Enumerate Modes with different refresh rates.  EnumDisplayModes
       guarantees that a particular mode will be enumerated only once.
       This flag specifies whether the refresh rate is taken into account
       when determining if a mode is unique. }
      DDEDM_RefreshRates = $01;

     { Enumerate VGA modes. Specify this flag if you wish to enumerate
       supported VGA modes such as mode 0x13 in addition to the usual
       ModeX modes (which are always enumerated if the application has
       previously called SetCooperativeLevel with the DDSCL_AllowModeX
       flag set). }
      DDEDM_StandardVGAModes = $02;

(***************************************

  DirectDraw SetCooperativeLevel flags.

***************************************)

     { Exclusive mode owner will be responsible for the entire primary
       surface. GDI can be ignored. used with DD }
      DDSCL_FullScreen = $01;

     { allow Ctrl_Alt_Del to work while in fullscreen exclusive mode }
      DDSCL_AllowReboot = $02;

     { prevents DDraw from modifying the application window.
       prevents DDraw from minimize/restore the application window on
       activation. }
      DDSCL_NoWindowChanges = $04;

     { app wants to work as a regular Windows application }
      DDSCL_Normal = $08;

     { app wants exclusive access }
      DDSCL_Exclusive = $010;

     { app can deal with non-windows display modes }
      DDSCL_AllowModeX = $040;

     { this window will receive the focus messages }
      DDSCL_SetFocusWindow = $080;

     { this window is associated with the DDRAW object and will cover
       the screen in fullscreen mode }
      DDSCL_SetDeviceWindow = $0100;

     { app wants DDRAW to create a window to be associated with the DDRAW
       object }
      DDSCL_CreateDeviceWindow = $0200;

     { App explicitly asks DDRAW/D3D to be multithread safe. This makes
       D3D take the global crtisec more frequently. }
      DDSCL_MultiThreaded = $0400;

     { App hints that it would like to keep the FPU set up for optimal
       Direct3D performance (single precision and exceptions disabled)
       so Direct3D does not need to explicitly set the FPU each time }
      DDSCL_FPUSetup = $0800;

     { App specifies that it needs either double precision FPU or FPU
       exceptions enabled. This makes Direct3D explicitly set the FPU
       state eah time it is called. Setting the flag will reduce
       Direct3D performance. The flag is assumed by default in DirectX 6
       and earlier. See also DDSCL_FPUSetup }
      DDSCL_FPUPreserve = $01000;

(***************************************

  DirectDraw blt flags.

***************************************)

     { Use the alpha information in the pixel format or the alpha channel
       surface attached to the destination surface as the alpha channel
       for this blt. }
      DDBlt_AlphaDest = $01;

     { Use the dwConstAlphaDest field in the TDDBltFx structure as the
       alpha channel for the destination surface for this blt. }
      DDBlt_AlphaDestConstOverride = $02;

     { The Neg suffix indicates that the destination surface becomes
       more transparent as the alpha value increases. (0 is opaque) }
      DDBlt_AlphaDestNeg = $04;

     { Use the lpDDSAlphaDest field in the TDDBltFx structure as the
       alpha channel for the destination for this blt. }
      DDBlt_AlphaDestSurfaceOverride = $08;

     { Use the dwAlphaEdgeBlend field in the TDDBltFx structure as the
       alpha channel for the edges of the image that border the color
       key colors. }
      DDBlt_AlphaEdgeBlend = $010;

     { Use the alpha information in the pixel format or the alpha channel
       surface attached to the source surface as the alpha channel for
       this blt. }
      DDBlt_AlphaSrc = $020;

     { Use the dwConstAlphaSrc field in the TDDBltFx structure as the
       alpha channel for the source for this blt. }
      DDBlt_AlphaSrcConstOverride = $040;

     { The Neg suffix indicates that the source surface becomes more
       transparent as the alpha value increases. (0 is opaque) }
      DDBlt_AlphaSrcNeg = $080;

     { Use the lpDDSAlphaSrc field in the TDDBltFx structure as the alpha
       channel for the source for this blt. }
      DDBlt_AlphaSrcSurfaceOverride = $0100;

     { Do this blt asynchronously through the FIFO in the order received.
       If there is no room in the hardware FIFO fail the call. }
      DDBlt_Async = $0200;

     { Uses the dwFillColor field in the TDDBltFx structure as the RGB
       color to fill the destination rectangle on the destination surface
       with. }
      DDBlt_ColorFill = $0400;

     { Uses the dwDDFx field in the TDDBltFx structure to specify the
       effects to use for the blt. }
      DDBlt_DDFx = $0800;

     { Uses the dwDDROPS field in the TDDBltFx structure to specify the
       ROPS that are not part of the Win32 API. }
      DDBlt_DDrops = $01000;

     { Use the color key associated with the destination surface. }
      DDBlt_KeyDest = $02000;

     { Use the dckDestColorkey field in the TDDBltFx structure as the color
       key for the destination surface. }
      DDBlt_KeyDestOverride = $04000;

     { Use the color key associated with the source surface. }
      DDBlt_KeySrc = $08000;

     { Use the dckSrcColorkey field in the TDDBltFx structure as the color
       key or the source surface. }
      DDBlt_KeySrcOverride = $010000;

     { Use the dwROP field in the TDDBltFx structure for the raster
       operation for this blt.  These ROPs are the same as the ones
       defined in the Win32 API. }
      DDBlt_ROP = $020000;

     { Use the dwRotationAngle field in the TDDBltFx structure as the
       angle (specified in 1/100th of a degree) to rotate the surface. }
      DDBlt_RotationAngle = $040000;

     { Z-buffered blt using the z-buffers attached to the source and
       destination surfaces and the dwZBufferOpCode field in the
       TDDBltFx structure as the z-buffer opcode. }
      DDBlt_ZBuffer = $080000;

     { Z-buffered blt using the dwConstDest Zfield and the
       dwZBufferOpCode field in the TDDBltFx structure as the z-buffer
       and z-buffer opcode respectively for the destination. }
      DDBlt_ZBufferDestConstOverride = $0100000;

     { Z-buffered blt using the lpDDSDestZBuffer field and the
       dwZBufferOpCode field in the TDDBltFx structure as the z-buffer
       and z-buffer opcode respectively for the destination. }
      DDBlt_ZBufferDestOverride = $0200000;

     { Z-buffered blt using the dwConstSrcZ field and the dwZBufferOpCode
       field in the TDDBltFx structure as the z-buffer and z-buffer opcode
       respectively for the source. }
      DDBlt_ZBufferSrcConstOverride = $0400000;

     { Z-buffered blt using the lpDDSSrcZBuffer field and the
       dwZBufferOpCode field in the TDDBltFx structure as the z-buffer and
       z-buffer opcode respectively for the source. }
      DDBlt_ZBufferSrcOverride = $0800000;

     { wait until the device is ready to handle the blt this will cause
       blt to not return DDErr_WasStillDrawing }
      DDBlt_Wait = $01000000;

     { Uses the dwFillDepth field in the TDDBltFx structure as the depth
       value to fill the destination rectangle on the destination
       Z-buffer surface with. }
      DDBlt_DepthFill = $02000000;

     { wait until the device is ready to handle the blt this will cause
       blt to not return DDErr_WasStillDrawing }
      DDBlt_DoNotWait = $08000000;

(***************************************

  BltFast flags.

***************************************)

      DDBltFast_NoColorKey = $0;
      DDBltFast_SrcColorKey = $01;
      DDBltFast_DestColorKey = $02;
      DDBltFast_Wait = $010;
      DDBltFast_DoNotWait = $020;

(***************************************

  Flip flags.

***************************************)

      DDFlip_Wait = $01;

     { Indicates that the target surface contains the even field of video
       data. This flag is only valid with an overlay surface. }
      DDFlip_Even = $02;

     { Indicates that the target surface contains the odd field of video
       data. This flag is only valid with an overlay surface. }
      DDFlip_Odd = $04;

     { Causes DirectDraw to perform the physical flip immediately and
       return to the application. Typically, what was the front buffer
       but is now the back buffer will still be visible (depending on
       timing) until the next vertical retrace. Subsequent operations
       involving the two flipped surfaces will not check to see if the
       physical flip has finished (i.e. will not return
       DDErr_WasStillDrawing for that reason (but may for other
       reasons)). This allows an application to perform Flips at a
       higher frequency than the monitor refresh rate, but may introduce
       visible artifacts. Only effective if DDCaps2_FLIPNOVSync is set.
       If that bit is not set, DDFlip_NoVSync has no effect. }
      DDFlip_NoVSync = $08;

     { Flip Interval Flags. These flags indicate how many vertical
       retraces to wait between each flip. The default is one. DirectDraw
       will return DDErr_WasStillDrawing for each surface involved in the
       flip until the specified number of vertical retraces has ocurred.
       Only effective if DDCaps2_FlipInterval is set. If that bit is not
       set, DDFlip_IntervalN has no effect. }
     { DirectDraw will flip on every other vertical sync }
      DDFlip_Interval2 = $02000000;

     { DirectDraw will flip on every third vertical sync }
      DDFlip_Interval3 = $03000000;

     { DirectDraw will flip on every fourth vertical sync }
      DDFlip_Interval4 = $04000000;

     { DirectDraw will flip and display a main stereo surface }
      DDFlip_Stereo = $010;

     { On IDirectDrawSurface7 and higher interfaces, the default is
       DDFlip_Wait. If you wish to override the default and use time
       when the accelerator is busy (as denoted by the DDErr_WasStillDrawing
       return code) then use DDFlip_DoNotWait. }
      DDFlip_DoNotWait = $020;

(***************************************

  DirectDraw surface overlay flags.

***************************************)

     { Use the alpha information in the pixel format or the alpha channel
       surface attached to the destination surface as the alpha channel for
       the destination overlay. }
      DDOver_AlphaDest = $01;

     { Use the dwConstAlphaDest field in the TDDOverlayFx structure as
       the destination alpha channel for this overlay. }
      DDOver_AlphaDestConstOverride = $02;

     { The Neg suffix indicates that the destination surface becomes
       more transparent as the alpha value increases. }
      DDOver_AlphaDestNeg = $04;

     { Use the lpDDSAlphaDest field in the TDDOverlayFx structure as the
       alpha channel destination for this overlay. }
      DDOver_AlphaDestSurfaceOverride = $08;

     { Use the dwAlphaEdgeBlend field in the TDDOverlayFx structure as the
       alpha channel for the edges of the image that border the color key
       colors. }
      DDOver_AlphaEdgeBlend = $010;

     { Use the alpha information in the pixel format or the alpha channel
       surface attached to the source surface as the source alpha channel
       for this overlay. }
      DDOver_AlphaSrc = $020;

     { Use the dwConstAlphaSrc field in the TDDOverlayFx structure as the
       source alpha channel for this overlay. }
      DDOver_AlphaSrcConstOverride = $040;

     { The Neg suffix indicates that the source surface becomes more
       transparent as the alpha value increases. }
      DDOver_AlphaSrcNeg = $080;

     { Use the lpDDSAlphaSrc field in the TDDOverlayFx structure as the
       alpha channel source for this overlay. }
      DDOver_AlphaSrcSurfaceOverride = $0100;

     { Turn this overlay off. }
      DDOver_Hide = $0200;

     { Use the color key associated with the destination surface. }
      DDOver_KeyDest = $0400;

     { Use the dckDestColorkey field in the TDDOverlayFx structure as the
       color key for the destination surface }
      DDOver_KeyDestOverride = $0800;

     { Use the color key associated with the source surface. }
      DDOver_KeySrc = $01000;

     { Use the dckSrcColorkey field in the TDDOverlayFx structure as the
       color key for the source surface. }
      DDOver_KeySrcOverride = $02000;

     { Turn this overlay on. }
      DDOver_Show = $04000;

     { Add a dirty rect to an emulated overlayed surface. }
      DDOver_AddDirtyRect = $08000;

     { Redraw all dirty rects on an emulated overlayed surface. }
      DDOver_RefreshDirtyRects = $010000;

     { Redraw the entire surface on an emulated overlayed surface. }
      DDOver_RefreshAll = $020000;

     { Use the overlay Fx flags to define special overlay Fx }
      DDOver_DDFx = $080000;

     { Autoflip the overlay when ever the video port autoflips }
      DDOver_AutoFlip = $0100000;

     { Display each field of video port data individually without causing
       any jittery artifacts }
      DDOver_BOB = $0200000;

     { Indicates that bob/weave decisions should not be overridden by other
       interfaces. }
      DDOver_OverrideBOBWeave = $0400000;

     { Indicates that the surface memory is composed of interleaved fields. }
      DDOver_Interleaved = $0800000;

     { Indicates that bob will be performed using hardware rather than
       software or emulated. }
      DDOver_BOBHardware = $01000000;

     { Indicates that overlay Fx structure contains valid ARGB scaling
       factors. }
      DDOver_ARGBScaleFactors = $02000000;

     { Indicates that ARGB scaling factors can be degraded to fit driver
       capabilities. }
      DDOver_DegradeARGBScaling = $04000000;

(***************************************

  DirectDrawSurface lock flags.

***************************************)

     { The default.  Set to indicate that Lock should return a valid memory
       Pointer to the top of the specified rectangle.  If no rectangle is
       specified then a Pointer to the top of the surface is returned. }
      DDLock_SurfaceMemoryPtr = $0;    {default}

     { Set to indicate that Lock should wait until it can obtain a valid
       memory Pointer before returning.  If this bit is set, Lock will never
       return DDErr_WasStillDrawing. }
      DDLock_Wait = $01;

     { Set if an event handle is being passed to Lock.  Lock will trigger
       the event when it can return the surface memory Pointer requested. }
      DDLock_Event = $02;

     { Indicates that the surface being locked will only be read from. }
      DDLock_ReadOnly = $010;

     { Indicates that the surface being locked will only be written to }
      DDLock_WriteOnly = $020;

     { Indicates that a system wide lock should not be taken when this
       surface is locked. This has several advantages (cursor responsiveness,
       ability to call more Windows functions, easier debugging) when
       locking video memory surfaces. However, an application specifying
       this flag must comply with a number of conditions documented in
       the help file. Furthermore, this flag cannot be specified when
       locking the primary. }
      DDLock_NoSysLock = $0800;

     { Used only with Direct3D Vertex Buffer Locks. Indicates that no
       vertices that were referred to in Draw*PrimtiveVB calls since the
       start of the frame (or the last lock without this flag) will be
       modified during the lock. This can be useful when one is only
       appending data to the vertex buffer }
      DDLock_NoOverwrite = $01000;

     { Indicates that no assumptions will be made about the contents of
       the surface or vertex buffer during this lock.
       This enables two things:
       -    Direct3D or the driver may provide an alternative memory
            area as the vertex buffer. This is useful when one plans to
            clear the contents of the vertex buffer and fill in new data.
       -    Drivers sometimes store surface data in a re-ordered format.
            When the application locks the surface, the driver is forced
            to un-re-order the surface data before allowing the
            application to see the surface contents.
            This flag is a hint to the driver that it can skip the
            un-re-ordering process since the application plans to overwrite
            every single pixel in the surface or locked rectangle (and so
            erase any un-re-ordered pixels anyway).
        Applications should always set this flag when they intend to
        overwrite the entire surface or locked rectangle. }
      DDLock_DiscardContents = $02000;

     { DDLock_OkToSwap is an older, less informative name for
       DDLock_DiscardContents }
      DDLock_OkToSwap = $02000;

     { On IDirectDrawSurface7 and higher interfaces, the default is
       DDLock_Wait. If you wish to override the default and use time
       when the accelerator is busy (as denoted by the DDErr_WasStillDrawing
       return code) then use DDLock_DoNotWait. }
      DDLock_DoNotWait = $04000;

(***************************************

  DirectDrawSurface PageLock flags.

***************************************)

     { No flags defined at present }

(***************************************

  DirectDrawSurface PageUnlock flags.

***************************************)

     { No flags defined at present }

(***************************************

  DirectDrawSurface Blt Fx flags.

***************************************)

     { If stretching, use arithmetic stretching along the Y axis for this
       blt. }
      DDBltFx_ArithStretchY = $01;

     { Do this blt mirroring the surface left to right.  Spin the surface
       around its y-axis. }
      DDBltFx_MirrorLeftRight = $02;

     { Do this blt mirroring the surface up and down.  Spin the surface
       around its x-axis. }
      DDBltFx_MirrorUpDown = $04;

     { Schedule this blt to avoid tearing. }
      DDBltFx_NoTearing = $08;

     { Do this blt rotating the surface one hundred and eighty degrees. }
      DDBltFx_Rotate180 = $010;

     { Do this blt rotating the surface two hundred and seventy degrees. }
      DDBltFx_Rotate270 = $020;

     { Do this blt rotating the surface ninety degrees. }
      DDBltFx_Rotate90 = $040;

     { Do this z blt using dwZBufferLow and dwZBufferHigh as range values
       specified to limit the bits copied from the source surface. }
      DDBltFx_ZBufferRange = $080;

     { Do this z blt adding the dwZBufferBaseDest to each of the sources
       z values before comparing it with the desting z values. }
      DDBltFx_ZBufferBaseDest = $0100;

(***************************************

  DirectDrawSurface overlay Fx flags.

***************************************)

     { If stretching, use arithmetic stretching along the Y axis for this
       overlay. }
      DDOverFx_ArithStretchY = $01;

     { Mirror the overlay across the vertical axis }
      DDOverFx_MirrorLeftRight = $02;

     { Mirror the overlay across the horizontal axis }
      DDOverFx_MirrorUpDown = $04;

(***************************************

  Flags for dwDDFx member of DDSpriteFx structure.

***************************************)

     { Use affine transformation matrix in fTransform member. }
      DDSpriteFx_AffineTransform = $01;

     { Use RGBA scaling factors in ddrgbaScaleFactors member. }
      DDSpriteFx_RGBAScaling = $02;

     { Degrade RGBA scaling factors to accommodate driver's capabilities. }
      DDSpriteFx_DegradeRGBAScaling = $04;

     { Do bilinear filtering of stretched or warped sprite. }
      DDSpriteFx_BilinearFilter = $08;

     { Do "blur" filtering of stretched or warped sprite. }
      DDSpriteFx_BlurFilter = $010;

     { Do "flat" filtering of stretched or warped sprite. }
      DDSpriteFx_FlatFilter = $020;

     { Degrade filtering operation to accommodate driver's capabilities. }
      DDSpriteFx_DegradeFilter = $040;

(***************************************

  DirectDraw WaitForVerticalBlank flags.

***************************************)

     { return when the vertical blank interval begins }
      DDWaitVB_BlockBegin = $01;

     { set up an event to trigger when the vertical blank begins }
      DDWaitVB_BlockBeginEvent = $02;

     { return when the vertical blank interval ends and display begins }
      DDWaitVB_BlockEnd = $04;

(***************************************

  DirectDraw GetFlipStatus flags.

***************************************)

     { is it OK to flip now? }
      DDGFS_CanFlip = $01;

     { is the last flip finished? }
      DDGFS_IsFlipDone = $02;

(***************************************

  DirectDraw GetBltStatus flags.

***************************************)

     { is it OK to blt now? }
      DDGBS_CanBlt = $01;

     { is the blt to the surface finished? }
      DDGBS_IsBltDone = $02;

(***************************************

  DirectDraw EnumOverlayZOrder flags.

***************************************)

     { Enumerate overlays back to front. }
      DDEnumOverlayZ_BackToFront = $0;

     { Enumerate overlays front to back }
      DDEnumOverlayZ_FrontToBack = $01;

(***************************************

  DirectDraw UpdateOverlayZOrder flags.

***************************************)

     { Send overlay to front }
      DDOverZ_SendToFront = $0;

     { Send overlay to back }
      DDOverZ_SendToBack = $01;

     { Move Overlay forward }
      DDOverZ_MoveForward = $02;

     { Move Overlay backward }
      DDOverZ_MoveBackward = $03;

     { Move Overlay in front of relative surface }
      DDOverZ_InsertInFrontOf = $04;

     { Move Overlay in back of relative surface }
      DDOverZ_InsertInBackOf = $05;

(***************************************

  DirectDraw SetGammaRamp flags.

***************************************)

     { Request calibrator to adjust the gamma ramp according to the
       physical properties of the display so that the result should
       appear identical on all systems. }
      DDSGR_Calibrate = $01;

(***************************************

  DirectDraw StartModeTest flags.

***************************************)

     { Indicates that the mode being tested has passed }
      DDSMT_IsTestRequired = $01;

(***************************************

  DirectDraw EvaluateMode flags.

***************************************)

     { Indicates that the mode being tested has passed }
      DDEM_ModePassed = $01;

     { Indicates that the mode being tested has failed }
      DDEM_ModeFailed = $02;

(***************************************


  DirectDraw return codes.

    The return values from DirectDraw
    Commands and Surface that return an
    HResult are codes from DirectDraw
    concerning the results of the action
    requested by DirectDraw.

***************************************)

     { Status is OK }
     { Issued by: DirectDraw Commands and all callbacks }
      DD_Ok = 0;

     { Microsoft should use this spelling instead }
      DD_Okay = 0;

     {$IfDef SpeedPascal}
      DD_False = 1;
     {$Else}
      DD_False = S_False;
     {$EndIf}

(***************************************

  DirectDraw EnumCallback return values.

    EnumCallback returns are used to
    control the flow of the DirectDraw
    and DirectDrawSurface object
    enumerations.   They can only be
    returned by enumeration callback
    routines.

***************************************)

     { stop the enumeration }
      DDEnumRet_Cancel = 0;

     { continue the enumeration }
      DDEnumRet_Ok = 1;

(***************************************

  DirectDraw errors.

    Errors are represented by negative
    values and cannot be combined.

***************************************)

      _FACDD = $876;
      Make_DDHResult = HResult( 1 shl 31 ) or HResult( _FACDD shl 16 );

     { This object is already initialized }
      DDErr_AlreadyInitialized = Make_DDHResult + 5;

     { This surface can not be attached to the requested surface. }
      DDErr_CanNotAttachSurface = Make_DDHResult + 10;

     { This surface can not be detached from the requested surface. }
      DDErr_CanNotDetachSurface = Make_DDHResult + 20;

     { Support is currently not available. }
      DDErr_CurrentlyNotAvail = Make_DDHResult + 40;

     { An exception was encountered while performing the requested operation }
      DDErr_Exception = Make_DDHResult + 55;

     { Generic failure. }
      DDErr_Generic = E_Fail;
     { Height of rectangle provided is not a multiple of reqd alignment }
      DDErr_HeightAlign = Make_DDHResult + 90;

     { Unable to match primary surface creation request with existing
       primary surface. }
      DDErr_IncompatiblePrimary = Make_DDHResult + 95;

     { One or more of the caps bits passed to the callback are incorrect. }
      DDErr_InvalidCaps = Make_DDHResult + 100;

     { DirectDraw does not support provided Cliplist. }
      DDErr_InvalidClipList = Make_DDHResult + 110;

     { DirectDraw does not support the requested mode }
      DDErr_InvalidMode = Make_DDHResult + 120;

     { DirectDraw received a Pointer that was an invalid DirectDraw object. }
      DDErr_InvalidObject = Make_DDHResult + 130;

     { One or more of the parameters passed to the callback function are
       incorrect.  }
      DDErr_InvalidParams = E_InvalidArg;

     { pixel format was invalid as specified }
      DDErr_InvalidPixelFormat = Make_DDHResult + 145;

     { Rectangle provided was invalid. }
      DDErr_InvalidRect = Make_DDHResult + 150;

     { Operation could not be carried out because one or more surfaces are
       locked }
      DDErr_LockedSurfaces = Make_DDHResult + 160;

     { There is no 3D present. }
      DDErr_No3D = Make_DDHResult + 170;

     { Operation could not be carried out because there is no alpha
       accleration hardware present or available. }
      DDErr_NoAlphaHW = Make_DDHResult + 180;

     { Operation could not be carried out because there is no stereo
       hardware present or available.  }
      DDErr_NoStereoHardware = Make_DDHResult + 181;

     { Operation could not be carried out because there is no hardware
       present which supports stereo surfaces }
      DDErr_NoSurfaceLeft = Make_DDHResult + 182;

     { no clip list available }
      DDErr_NoClipList = Make_DDHResult + 205;

     { Operation could not be carried out because there is no color
       conversion hardware present or available. }
      DDErr_NoColorConvHW = Make_DDHResult + 210;

     { Create function called without DirectDraw object method
       SetCooperativeLevel being called. }
      DDErr_NoCooperativeLevelSet = Make_DDHResult + 212;

     { Surface doesn't currently have a color key }
      DDErr_NoColorKey = Make_DDHResult + 215;

     { Operation could not be carried out because there is no hardware
       support of the dest color key. }
      DDErr_NoColorKeyHW = Make_DDHResult + 220;

     { No DirectDraw support possible with current display driver }
      DDErr_NoDirectDrawSupport = Make_DDHResult + 222;

     { Operation requires the application to have exclusive mode but the
       application does not have exclusive mode. }
      DDErr_NoExclusiveMode = Make_DDHResult + 225;

     { Flipping visible surfaces is not supported. }
      DDErr_NoFlipHW = Make_DDHResult + 230;

     { There is no GDI present. }
      DDErr_NoGDI = Make_DDHResult + 240;

     { Operation could not be carried out because there is no hardware
       present or available. }
      DDErr_NoMirrorHW = Make_DDHResult + 250;

     { Requested item was not found }
      DDErr_NotFound = Make_DDHResult + 255;

     { Operation could not be carried out because there is no overlay
       hardware present or available.  }
      DDErr_NoOverlayHW = Make_DDHResult + 260;

     { Operation could not be carried out because the source and destination
       rectangles are on the same surface and overlap each other. }
      DDErr_OverLappingRects = Make_DDHResult + 270;

     { Operation could not be carried out because there is no appropriate
       raster op hardware present or available. }
      DDErr_NoRasterOpHW = Make_DDHResult + 280;

     { Operation could not be carried out because there is no rotation
       hardware present or available. }
      DDErr_NoRotationHW = Make_DDHResult + 290;

     { Operation could not be carried out because there is no hardware
       support for stretching }
      DDErr_NoStretchHW = Make_DDHResult + 310;

     { DirectDrawSurface is not in 4 bit color palette and the requested
       operation requires 4 bit color palette. }
      DDErr_Not4BitColor = Make_DDHResult + 316;

     { DirectDrawSurface is not in 4 bit color index palette and the
       requested operation requires 4 bit color index palette. }
      DDErr_Not4BitColorIndex = Make_DDHResult + 317;

     { DirectDraw Surface is not in 8 bit color mode and the requested
       operation requires 8 bit color. }
      DDErr_Not8BitColor = Make_DDHResult + 320;

     { Operation could not be carried out because there is no texture
       mapping hardware present or available. }
      DDErr_NoTextureHW = Make_DDHResult + 330;

     { Operation could not be carried out because there is no hardware
       support for vertical blank synchronized operations. }
      DDErr_NoVSyncHW = Make_DDHResult + 335;

     { Operation could not be carried out because there is no hardware
       support for zbuffer blting. }
      DDErr_NoZBufferHW = Make_DDHResult + 340;

     { Overlay surfaces could not be z layered based on their BltOrder
       because the hardware does not support z layering of overlays. }
      DDErr_NoZOverlayHW = Make_DDHResult + 350;

     { The hardware needed for the requested operation has already been
       allocated. }
      DDErr_OutOfCaps = Make_DDHResult + 360;

     { DirectDraw does not have enough memory to perform the operation. }
      DDErr_OutOfMemory = E_OutOfMemory;
     { DirectDraw does not have enough memory to perform the operation. }
      DDErr_OutOfVideoMemory = Make_DDHResult + 380;

     { hardware does not support clipped overlays }
      DDErr_OverlayCantClip = Make_DDHResult + 382;

     { Can only have ony color key active at one time for overlays }
      DDErr_OverlayColorKeyOnlyOneActive = Make_DDHResult + 384;

     { Access to this palette is being refused because the palette is
       already locked by another thread. }
      DDErr_PaletteBusy = Make_DDHResult + 387;

     { No src color key specified for this operation. }
      DDErr_ColorKeyNotSet = Make_DDHResult + 400;

     { This surface is already attached to the surface it is being
       attached to. }
      DDErr_SurfaceAlreadyAttached = Make_DDHResult + 410;

     { This surface is already a dependency of the surface it is being
       made a dependency of. }
      DDErr_SurfaceAlreadyDependent = Make_DDHResult + 420;

     { Access to this surface is being refused because the surface is
       already locked by another thread. }
      DDErr_SurfaceBusy = Make_DDHResult + 430;

     { Access to this surface is being refused because no driver exists
       which can supply a Pointer to the surface.  This is most likely
       to happen when attempting to lock the primary surface when no
       DCI provider is present.  Will also happen on attempts to lock
       an optimized surface. }
      DDErr_CantLockSurface = Make_DDHResult + 435;

     { Access to Surface refused because Surface is obscured. }
      DDErr_SurfaceIsObscured = Make_DDHResult + 440;

     { Access to this surface is being refused because the surface is
       gone.  The DirectDrawSurface object representing this surface
       should have Restore called on it. }
      DDErr_SurfaceLost = Make_DDHResult + 450;

     { The requested surface is not attached. }
      DDErr_SurfaceNotAttached = Make_DDHResult + 460;

     { Height requested by DirectDraw is too large. }
      DDErr_TooBigHeight = Make_DDHResult + 470;

     { Size requested by DirectDraw is too large --  The individual height
       and width are OK. }
      DDErr_TooBigSize = Make_DDHResult + 480;

     { Width requested by DirectDraw is too large. }
      DDErr_TooBigWidth = Make_DDHResult + 490;

     { Action not supported. }
      DDErr_Unsupported = E_NotImpl;

     { FourCC format requested is unsupported by DirectDraw }
      DDErr_UnsupportedFormat = Make_DDHResult + 510;

     { Bitmask in the pixel format requested is unsupported by DirectDraw }
      DDErr_UnsupportedMask = Make_DDHResult + 520;

     { The specified stream contains invalid data }
      DDErr_InvalidStream = Make_DDHResult + 521;

     { vertical blank is in progress }
      DDErr_VerticalBlankInProgress = Make_DDHResult + 537;

     { Informs DirectDraw that the previous Blt which is transfering
       information to or from this Surface is incomplete. }
      DDErr_WasStillDrawing = Make_DDHResult + 540;

     { The specified surface type requires specification of the Complex flag }
      DDErr_DDSCapsComplexRequired = Make_DDHResult + 542;

     { Rectangle provided was not horizontally aligned on reqd. boundary }
      DDErr_XAlign = Make_DDHResult + 560;

     { The GUID passed to DirectDrawCreate is not a valid DirectDraw driver
       identifier. }
      DDErr_InvalidDirectDrawGUID = Make_DDHResult + 561;

     { A DirectDraw object representing this driver has already been created
       for this process. }
      DDErr_DirectDrawAlreadyCreated = Make_DDHResult + 562;

     { A hardware only DirectDraw object creation was attempted but the
       driver did not support any hardware. }
      DDErr_NoDirectDrawHW = Make_DDHResult + 563;

     { this process already has created a primary surface }
      DDErr_PrimarySurfaceAlreadyExists = Make_DDHResult + 564;

     { software emulation not available. }
      DDErr_NoEmulation = Make_DDHResult + 565;

     { region passed to Clipper::GetClipList is too small. }
      DDErr_RegionTooSmall = Make_DDHResult + 566;

     { an attempt was made to set a clip list for a clipper object that
       is already monitoring an hwnd. }
      DDErr_ClipperIsUsingHWnd = Make_DDHResult + 567;

     { No clipper object attached to surface object }
      DDErr_NoClipperAttached = Make_DDHResult + 568;

     { Clipper notification requires an HWnd or no HWnd has previously
       been set as the CooperativeLevel HWnd. }
      DDErr_NoHWnd = Make_DDHResult + 569;

     { HWnd used by DirectDraw CooperativeLevel has been subclassed,
       this prevents DirectDraw from restoring state. }
      DDErr_HWndSubclassed = Make_DDHResult + 570;

     { The CooperativeLevel HWnd has already been set. It can not be
       reset while the process has surfaces or palettes created. }
      DDErr_HWndAlreadySet = Make_DDHResult + 571;

     { No palette object attached to this surface. }
      DDErr_NoPaletteAttached = Make_DDHResult + 572;

     { No hardware support for 16 or 256 color palettes. }
      DDErr_NoPaletteHW = Make_DDHResult + 573;

     { If a clipper object is attached to the source surface passed into a
       BltFast call. }
      DDErr_BltFastCantClip = Make_DDHResult + 574;

     { No blter. }
      DDErr_NoBltHW = Make_DDHResult + 575;

     { No DirectDraw ROP hardware. }
      DDErr_NoDDROPSHW = Make_DDHResult + 576;

     { returned when GetOverlayPosition is called on a hidden overlay }
      DDErr_OverlayNotVisible = Make_DDHResult + 577;

     { returned when GetOverlayPosition is called on a overlay that
       UpdateOverlay has never been called on to establish a destination. }
      DDErr_NoOverlayDest = Make_DDHResult + 578;

     { returned when the position of the overlay on the destionation is no
       longer legal for that destination. }
      DDErr_InvalidPosition = Make_DDHResult + 579;

     { returned when an overlay member is called for a non-overlay surface }
      DDErr_NotAOverlaySurface = Make_DDHResult + 580;

     { An attempt was made to set the cooperative level when it was already
       set to exclusive. }
      DDErr_ExclusiveModeAlreadySet = Make_DDHResult + 581;

     { An attempt has been made to flip a surface that is not flippable. }
      DDErr_NotFlippable = Make_DDHResult + 582;

     { Can't duplicate primary & 3D surfaces, or surfaces that are
       implicitly created. }
      DDErr_CantDuplicate = Make_DDHResult + 583;

     { Surface was not locked.  An attempt to unlock a surface that was
       not locked at all, or by this process, has been attempted. }
      DDErr_NotLocked = Make_DDHResult + 584;

     { Windows can not create any more DCs, or a DC was requested for a
       palette-indexed surface when the surface had no palette AND the
       display mode was not palette-indexed (in this case DirectDraw
       cannot select a proper palette into the DC) }
      DDErr_CantCreateDC = Make_DDHResult + 585;

     { No DC was ever created for this surface. }
      DDErr_NoDC = Make_DDHResult + 586;

     { This surface can not be restored because it was created in a
       different mode. }
      DDErr_WrongMode = Make_DDHResult + 587;

     { This surface can not be restored because it is an implicitly created
       surface. }
      DDErr_ImplicitlyCreated = Make_DDHResult + 588;

     { The surface being used is not a palette-based surface }
      DDErr_NotPalettized = Make_DDHResult + 589;

     { The display is currently in an unsupported mode }
      DDErr_UnsupportedMode = Make_DDHResult + 590;

     { Operation could not be carried out because there is no mip-map
       texture mapping hardware present or available. }
      DDErr_NoMipMapHW = Make_DDHResult + 591;

     { The requested action could not be performed because the surface was
       of the wrong type. }
      DDErr_InvalidSurfaceType = Make_DDHResult + 592;

     { Device does not support optimized surfaces, therefore no video memory
       optimized surfaces }
      DDErr_NoOptimizeHW = Make_DDHResult + 600;

     { Surface is an optimized surface, but has not yet been allocated any
       memory }
      DDErr_NotLoaded = Make_DDHResult + 601;

     { Attempt was made to create or set a device window without first
       setting the focus window }
      DDErr_NoFocusWindow = Make_DDHResult + 602;

     { Attempt was made to set a palette on a mipmap sublevel }
      DDErr_NonOnMipMapSublevel = Make_DDHResult + 603;

     { A DC has already been returned for this surface. Only one DC can be
       retrieved per surface. }
      DDErr_DCAlreadyCreated = Make_DDHResult + 620;

     { An attempt was made to allocate non-local video memory from a device
       that does not support non-local video memory. }
      DDErr_NoNonLocalVidMem = Make_DDHResult + 630;

     { The attempt to page lock a surface failed. }
      DDErr_CantPageLock = Make_DDHResult + 640;

     { The attempt to page unlock a surface failed. }
      DDErr_CantPageUnlock = Make_DDHResult + 660;

     { An attempt was made to page unlock a surface with no outstanding
       page locks. }
      DDErr_NotPageLocked = Make_DDHResult + 680;

     { There is more data available than the specified buffer size could
       hold }
      DDErr_MoreData = Make_DDHResult + 690;

     { The data has expired and is therefore no longer valid. }
      DDErr_Expired = Make_DDHResult + 691;

     { The mode test has finished executing. }
      DDErr_TestFinished = Make_DDHResult + 692;

     { The mode test has switched to a new mode. }
      DDErr_NewMode = Make_DDHResult + 693;

     { D3D has not yet been initialized. }
      DDErr_D3DNotInitialized = Make_DDHResult + 694;

     { The video port is not active }
      DDErr_VideoNotActive = Make_DDHResult + 695;

     { The monitor does not have EDID data. }
      DDErr_NoMonitorInformation = Make_DDHResult + 696;

     { The driver does not enumerate display mode refresh rates. }
      DDErr_NoDriverSupport = Make_DDHResult + 697;

     { Surfaces created by one direct draw device cannot be used directly
       by another direct draw device. }
      DDErr_DeviceDoesntOwnSurface = Make_DDHResult + 699;

     { An attempt was made to invoke an interface member of a DirectDraw
       object created by CoCreateInstance() before it was initialized. }
     {$IfDef SpeedPascal}
      DDErr_NotInitialized = -2147221008;
     {$Else}
      DDErr_NotInitialized = CO_E_NotInitialized;
     {$EndIf}

(***************************************

  Alpha bit depth constants.

***************************************)

    Type
      HMonitor = THandle;
     {$IfDef SpeedPascal}
      TDDEnumCallbackA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer ): BOOL; APIEntry;
      TDDEnumCallbackW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer ): BOOL; APIEntry;
     {$Else}
     {$IfDef VirtualPascal}
     {&StdCall+}
      TDDEnumCallbackA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer ): BOOL;
      TDDEnumCallbackW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer ): BOOL;
     {&StdCall-}
     {$Else}
     {$IfDef FreePascal}
      TDDEnumCallbackA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer ): BOOL; StdCall;
      TDDEnumCallbackW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer ): BOOL; StdCall;
     {$Else}
     {$IfDef Delphi}
      TDDEnumCallbackA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer ): BOOL; StdCall;
      TDDEnumCallbackW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer ): BOOL; StdCall;
     {$Else}
      Not yet implemented.
     {$EndIf} {D}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}

     {$IfDef UNICODE}
      TDDEnumCallback = TDDEnumCallbackW;
     {$Else}
      TDDEnumCallback = TDDEnumCallbackA;
     {$EndIf} {UniCode}

     {$IfDef SpeedPascal}
      TDDEnumCallbackExA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer; Monitor: HMonitor ): BOOL; APIEntry;
      TDDEnumCallbackExW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer; Monitor: HMonitor ): BOOL; APIEntry;
     {$Else}
     {$IfDef VirtualPascal}
     {&StdCall+}
      TDDEnumCallbackExA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer; Monitor: HMonitor ): BOOL;
      TDDEnumCallbackExW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer; Monitor: HMonitor ): BOOL;
     {&StdCall-}
     {$Else}
     {$IfDef FreePascal}
      TDDEnumCallbackExA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer; Monitor: HMonitor ): BOOL; StdCall;
      TDDEnumCallbackExW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer; Monitor: HMonitor ): BOOL; StdCall;
     {$Else}
     {$IfDef Delphi}
      TDDEnumCallbackExA = Function( lpGUID: PGUID; lpDriverDescription: PAnsiChar; lpDriverName: PAnsiChar; lpContext: Pointer; Monitor: HMonitor ): BOOL; StdCall;
      TDDEnumCallbackExW = Function( lpGUID: PGUID; lpDriverDescription: PWideChar; lpDriverName: PWideChar; lpContext: Pointer; Monitor: HMonitor ): BOOL; StdCall;
     {$Else}
      Not yet implemented.
     {$EndIf} {D}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}

     {$IfDef UNICODE}
      TDDEnumCallbackEx = TDDEnumCallbackExW;
     {$Else}
      TDDEnumCallbackEx = TDDEnumCallbackExA;
     {$EndIf} {UniCode}

    Var
     {$IfDef SpeedPascal}
      DirectDrawEnumerateA: Function( lpCallback: TDDEnumCallbackA; lpContext: Pointer ): HResult; APIEntry;
      DirectDrawEnumerateW: Function( lpCallback: TDDEnumCallbackW; lpContext: Pointer ): HResult; APIEntry;
      DirectDrawEnumerate: Function( lpCallback: TDDEnumCallback; lpContext: Pointer ): HResult; APIEntry;
      DirectDrawEnumerateExA: Function( lpCallback: TDDEnumCallbackExA; lpContext: Pointer; dwFlags: DWord ): HResult; APIEntry;
      DirectDrawEnumerateExW: Function( lpCallback: TDDEnumCallbackExW; lpContext: Pointer; dwFlags: DWord ): HResult; APIEntry;
      DirectDrawEnumerateEx: Function( lpCallback: TDDEnumCallbackEx; lpContext: Pointer; dwFlags: DWord ): HResult; APIEntry;
      DirectDrawCreate: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw; pUnkOuter: IUnknown ): HResult; APIEntry;
      DirectDrawCreateEx: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw7; Const iid: TGUID; pUnkOuter: IUnknown ): HResult; APIEntry;
      DirectDrawCreateClipper: Function( dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; APIEntry;
     {$Else}
     {$IfDef VirtualPascal}
     {&StdCall+}
      DirectDrawEnumerateA: Function( lpCallback: TDDEnumCallbackA; lpContext: Pointer ): HResult;
      DirectDrawEnumerateW: Function( lpCallback: TDDEnumCallbackW; lpContext: Pointer ): HResult;
      DirectDrawEnumerate: Function( lpCallback: TDDEnumCallback; lpContext: Pointer ): HResult;
      DirectDrawEnumerateExA: Function( lpCallback: TDDEnumCallbackExA; lpContext: Pointer; dwFlags: DWord ): HResult;
      DirectDrawEnumerateExW: Function( lpCallback: TDDEnumCallbackExW; lpContext: Pointer; dwFlags: DWord ): HResult;
      DirectDrawEnumerateEx: Function( lpCallback: TDDEnumCallbackEx; lpContext: Pointer; dwFlags: DWord ): HResult;
      DirectDrawCreate: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw; pUnkOuter: IUnknown ): HResult;
      DirectDrawCreateEx: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw7; Const iid: TGUID; pUnkOuter: IUnknown ): HResult;
      DirectDrawCreateClipper: Function( dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult;
     {&StdCall-}
     {$Else}
     {$IfDef FreePascal}
      DirectDrawEnumerateA: Function( lpCallback: TDDEnumCallbackA; lpContext: Pointer ): HResult; StdCall;
      DirectDrawEnumerateW: Function( lpCallback: TDDEnumCallbackW; lpContext: Pointer ): HResult; StdCall;
      DirectDrawEnumerate: Function( lpCallback: TDDEnumCallback; lpContext: Pointer ): HResult; StdCall;
      DirectDrawEnumerateExA: Function( lpCallback: TDDEnumCallbackExA; lpContext: Pointer; dwFlags: DWord ): HResult; StdCall;
      DirectDrawEnumerateExW: Function( lpCallback: TDDEnumCallbackExW; lpContext: Pointer; dwFlags: DWord ): HResult; StdCall;
      DirectDrawEnumerateEx: Function( lpCallback: TDDEnumCallbackEx; lpContext: Pointer; dwFlags: DWord ): HResult; StdCall;
      DirectDrawCreate: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw; pUnkOuter: IUnknown ): HResult; StdCall;
      DirectDrawCreateEx: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw7; Const iid: TGUID; pUnkOuter: IUnknown ): HResult; StdCall;
      DirectDrawCreateClipper: Function( dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
     {$Else}
     {$IfDef Delphi}
      DirectDrawEnumerateA: Function( lpCallback: TDDEnumCallbackA; lpContext: Pointer ): HResult; StdCall;
      DirectDrawEnumerateW: Function( lpCallback: TDDEnumCallbackW; lpContext: Pointer ): HResult; StdCall;
      DirectDrawEnumerate: Function( lpCallback: TDDEnumCallback; lpContext: Pointer ): HResult; StdCall;
      DirectDrawEnumerateExA: Function( lpCallback: TDDEnumCallbackExA; lpContext: Pointer; dwFlags: DWord ): HResult; StdCall;
      DirectDrawEnumerateExW: Function( lpCallback: TDDEnumCallbackExW; lpContext: Pointer; dwFlags: DWord ): HResult; StdCall;
      DirectDrawEnumerateEx: Function( lpCallback: TDDEnumCallbackEx; lpContext: Pointer; dwFlags: DWord ): HResult; StdCall;
      DirectDrawCreate: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw; pUnkOuter: IUnknown ): HResult; StdCall;
      DirectDrawCreateEx: Function( lpGUID: PGUID; Var lplpDD: IDirectDraw7; Const iid: TGUID; pUnkOuter: IUnknown ): HResult; StdCall;
      DirectDrawCreateClipper: Function( dwFlags: DWord; Var lplpDDClipper: IDirectDrawClipper; pUnkOuter: IUnknown ): HResult; StdCall;
     {$Else}
      Not yet implemented.
     {$EndIf} {D}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}

(***************************************

  Flags for DirectDrawEnumerateEx.

    DirectDrawEnumerateEx supercedes
    DirectDrawEnumerate. You must use
    GetProcAddress to obtain a function
    Pointer (of type LPDirectDrawEnumerateEx)
    to DirectDrawEnumerateEx. By
    default, only the primary display
    device is enumerated.
    DirectDrawEnumerate is equivalent to
    DirectDrawEnumerate(,,DDEnum_NonDisplayDevices)

***************************************)

    Const
     { This flag causes enumeration of any GDI display devices which are
       part of the Windows Desktop }
      DDEnum_AttachedSecondaryDevices = $01;

     { This flag causes enumeration of any GDI display devices which are
       not part of the Windows Desktop }
      DDEnum_DetachedSecondaryDevices = $02;

     { This flag causes enumeration of non-display devices }
      DDEnum_NonDisplayDevices = $04;

      RegStr_Key_DDHW_Description = 'Description';
      RegStr_Key_DDHW_DriverName = 'DriverName';
      RegStr_Path_DDHW = 'Hardware\DirectDrawDrivers';

      DDCreate_HardwareOnly = $01;
      DDCreate_EmulationOnly = $02;

(***************************************

  Functions for interpreting DDeviceIdentifier2.dwWHQLLevel.

***************************************)

    Function Get_WHQL_Year( dwWHQLLevel: DWord ): DWord;
    Function Get_WHQL_Month( dwWHQLLevel: DWord ): DWord;
    Function Get_WHQL_Day( dwWHQLLevel: DWord ): DWord;

(*****************************************************************************

   Copyright (C) 1996-1997 Microsoft Corporation.  All Rights Reserved.

   File:       dvp.h
   Content:    DirectDrawVideoPort include file

*****************************************************************************)

    Const
     { GUIDS used by DirectDrawVideoPort objects }
      DDVPType_E_HRefH_VRefH: TGUID = ( D1:$54F39980; D2:$DA60; D3:$11CF; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
      DDVPType_E_HRefH_VRefL: TGUID = ( D1:$92783220; D2:$DA60; D3:$11CF; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
      DDVPType_E_HRefL_VRefH: TGUID = ( D1:$A07A02E0; D2:$DA60; D3:$11CF; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
      DDVPType_E_HRefL_VRefL: TGUID = ( D1:$E09C77E0; D2:$DA60; D3:$11CF; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
      DDVPType_CCIR656: TGUID = ( D1:$FCA326A0; D2:$DA60; D3:$11CF; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
      DDVPType_BrookTree: TGUID = ( D1:$1352A560; D2:$DA61; D3:$11CF; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
      DDVPType_Philips: TGUID = ( D1:$332CF160; D2:$DA61; D3:$11CF; D4:( $9B, $06, $0, $A0, $C9, $03, $A3, $B8 ) );
     { GUIDS used to describe connections }

(***************************************

  DirectDraw Structures.

    Various structures used to invoke DirectDraw.

***************************************)

    Type
     { TDDVideoPortConnect }
      PDDVideoPortConnect = ^TDDVideoPortConnect;
      TDDVideoPortConnect = packed Record
                              dwSize,             { size of the TDDVideoPortConnect structure }
                              dwPortWidth: DWord; { Width of the video port }
                              guidTypeID: TGUID;  { Description of video port connection }
                              dwFlags,            { Connection flags }
                              dwReserved1: DWord; { Reserved, set to zero. }
                            End;

     { TDDVideoPortCaps }
      PDDVideoPortCaps = ^TDDVideoPortCaps;
      TDDVideoPortCaps = packed Record
                           dwSize,                        { size of the TDDVideoPortCaps structure }
                           dwFlags,                       { indicates which fields contain data }
                           dwMaxWidth,                    { max width of the video port field }
                           dwMaxVBIWidth,                 { max width of the VBI data }
                           dwMaxHeight,                   { max height of the video port field }
                           dwVideoPortID,                 { Video port ID (0 - (dwMaxVideoPorts -1)) }
                           dwCaps,                        { Video port capabilities }
                           dwFx,                          { More video port capabilities }
                           dwNumAutoFlipSurfaces,         { Number of autoflippable surfaces }
                           dwAlignVideoPortBoundary,      { Byte restriction of placement within the surface }
                           dwAlignVideoPortPrescaleWidth, { Byte restriction of width after prescaling }
                           dwAlignVideoPortCropBoundary,  { Byte restriction of left cropping }
                           dwAlignVideoPortCropWidth,     { Byte restriction of cropping width }
                           dwPreshrinkXStep,              { Width can be shrunk in steps of 1/x }
                           dwPreshrinkYStep,              { Height can be shrunk in steps of 1/x }
                           dwNumVBIAutoFlipSurfaces,      { Number of VBI autoflippable surfaces }
                           dwNumPreferredAutoflip: DWord; { Optimal number of autoflippable surfaces for hardware }
                           wNumFilterTapsX,               { Number of taps the prescaler uses in the X direction (0 - no prescale, 1 - replication, etc.) }
                           wNumFilterTapsY: Word;         { Number of taps the prescaler uses in the Y direction (0 - no prescale, 1 - replication, etc.) }
                         End;

    Const
     { The dwMaxWidth and dwMaxVBIWidth members are valid }
      DDVPD_Width = $01;

     { The dwMaxHeight member is valid }
      DDVPD_Height = $02;

     { The dwVideoPortID member is valid }
      DDVPD_ID = $04;

     { The dwCaps member is valid }
      DDVPD_Caps = $08;

     { The dwFx member is valid }
      DDVPD_Fx = $010;

     { The dwNumAutoFlipSurfaces member is valid }
      DDVPD_AutoFlip = $020;

     { All of the alignment members are valid }
      DDVPD_Align = $040;

     { The dwNumPreferredAutoflip member is valid }
      DDVPD_PreferredAutoFlip = $080;

     { The wNumFilterTapsX and wNumFilterTapsY fields are valid }
      DDVPD_FilterQuality = $0100;

    Type
     { TDDVideoPortDesc }
      PDDVideoPortDesc = ^TDDVideoPortDesc;
      TDDVideoPortDesc = packed Record
                           dwSize,                             { size of the TDDVideoPortDesc structure }
                           dwFieldWidth,                       { width of the video port field }
                           dwVBIWidth,                         { width of the VBI data }
                           dwFieldHeight,                      { height of the video port field }
                           dwMicrosecondsPerField,             { Microseconds per video field }
                           dwMaxPixelsPerSecond,               { Maximum pixel rate per second }
                           dwVideoPortID,                      { Video port ID (0 - (dwMaxVideoPorts -1)) }
                           dwReserved1: DWord;                 { Reserved for future use - set to zero }
                           VideoPortType: TDDVideoPortConnect; { Description of video port connection }
                           dwReserved2,                        { Reserved for future use - set to zero }
                           dwReserved3: DWord;                 { Reserved for future use - set to zero }
                         End;
     { TDDVideoPortInfo }
      PDDVideoPortInfo = ^TDDVideoPortInfo;
      TDDVideoPortInfo = packed Record
                           dwSize,                                { Size of the structure }
                           dwOriginX,                             { Placement of the video data within the surface }
                           dwOriginY,                             { Placement of the video data within the surface }
                           dwVPFlags: DWord;                      { Video port options }
                           rCrop: TRect;                          { Cropping rectangle (optional) }
                           dwPrescaleWidth,                       { Determines pre-scaling/zooming in the X direction (optional) }
                           dwPrescaleHeight: DWord;               { Determines pre-scaling/zooming in the Y direction (optional) }
                           lpddpfInputFormat,                     { Video format written to the video port }
                           lpddpfVBIInputFormat,                  { Input format of the VBI data }
                           lpddpfVBIOutputFormat: PDDPixelFormat; { Output format of the data }
                           dwVBIHeight,                           { Specifies the number of lines of data within the vertical blanking interval }
                           dwReserved1,                           { Reserved for future use - set to zero }
                           dwReserved2: DWord;                    { Reserved for future use - set to zero }
                         End;
     { TDDVideoPortBandWidth }
      PDDVideoPortBandWidth = ^TDDVideoPortBandWidth;
      TDDVideoPortBandWidth = packed Record
                                dwSize,               { Size of the structure }
                                dwCaps,
                                dwOverlay,            { Zoom factor at which overlay is supported }
                                dwColorkey,           { Zoom factor at which overlay w/ colorkey is supported }
                                dwYInterpolate,       { Zoom factor at which overlay w/ Y interpolation is supported }
                                dwYInterpAndColorkey, { Zoom factor at which ovelray w/ Y interpolation and colorkeying is supported }
                                dwReserved1,          { Reserved for future use - set to zero }
                                dwReserved2: DWord;   { Reserved for future use - set to zero }
                              End;
     { TDDVideoPortStatus }
      PDDVideoPortStatus = ^TDDVideoPortStatus;
      TDDVideoPortStatus = packed Record
                             dwSize: DWord;                      { Size of the structure }
                             bInUse: BOOL;                       { TRUE if video port is currently being used }
                             dwFlags,                            { Currently not used }
                             dwReserved1: DWord;                 { Reserved for future use }
                             VideoPortType: TDDVideoPortConnect; { Information about the connection }
                             dwReserved2,                        { Reserved for future use }
                             dwReserved3: DWord;                 { Reserved for future use }
                           End;

(***************************************

  Video Port flags.

    All flags are bit flags.

***************************************)

    Const

(***************************************

  VideoPort TDDVideoPortConnect flags.

***************************************)

     { When this is set by the driver and passed to the client, this
       indicates that the video port is capable of double clocking the data.
       When this is set by the client, this indicates that the video port
       should enable double clocking.  This flag is only valid with external
       syncs. }
      DDVPConnect_DoubleClock = $01;

     { When this is set by the driver and passed to the client, this
       indicates that the video port is capable of using an external VAct
       signal. When this is set by the client, this indicates that the
       video port should use the external VAct signal. }
      DDVPConnect_VAct = $02;

     { When this is set by the driver and passed to the client, this
       indicates that the video port is capable of treating even fields
       like odd fields and visa versa.  When this is set by the client,
       this indicates that the video port should treat even fields like odd
       fields. }
      DDVPConnect_InvertPolarity = $04;

     { Indicates that any data written to the video port during the VRef
       period will not be written into the frame buffer. This flag is read
       only. }
      DDVPConnect_DiscardsVRefData = $08;

     { When this is set be the driver and passed to the client, this
       indicates that the device will write half lines into the frame
       buffer if half lines are provided by the decoder.  If this is set
       by the client, this indicates that the decoder will be supplying
       half lines. }
      DDVPConnect_HalfLine = $010;

     { Indicates that the signal is interlaced. This flag is only set by
       the client. }
      DDVPConnect_Interlaced = $020;

     { Indicates that video port is shareable and that this video port
       will use the even fields.  This flag is only set by the client. }
      DDVPConnect_ShareEven = $040;

     { Indicates that video port is shareable and that this video port
       will use the odd fields.  This flag is only set by the client. }
      DDVPConnect_ShareOdd = $080;

(***************************************

  VideoPort TDDVideoPortDesc Caps.

***************************************)

     { Flip can be performed automatically to avoid tearing. }
      DDVPCaps_AutoFlip = $01;

     { Supports interlaced video }
      DDVPCaps_Interlaced = $02;

     { Supports non-interlaced video }
      DDVPCaps_NonInterlaced = $04;

     { Indicates that the device can return whether the current field
       of an interlaced signal is even or odd. }
      DDVPCaps_ReadBackField = $08;

     { Indicates that the device can return the current line of video
       being written into the frame buffer. }
      DDVPCaps_ReadBackLine = $010;

     { Allows two gen-locked video streams to share a single video port,
       where one stream uses the even fields and the other uses the odd
       fields. Separate parameters (including address, scaling,
       cropping, etc.) are maintained for both fields.) }
      DDVPCaps_Shareable = $020;

     { Even fields of video can be automatically discarded. }
      DDVPCaps_SkipEvenFields = $040;

     { Odd fields of video can be automatically discarded. }
      DDVPCaps_SkipOddFields = $080;

     { Indicates that the device is capable of driving the graphics
       VSync with the video port VSync. }
      DDVPCaps_SyncMaster = $0100;

     { Indicates that data within the vertical blanking interval can
       be written to a different surface. }
      DDVPCaps_VBISurface = $0200;

     { Indicates that the video port can perform color operations
       on the incoming data before it is written to the frame buffer. }
      DDVPCaps_ColorControl = $0400;

     { Indicates that the video port can accept VBI data in a different
       width or format than the regular video data. }
      DDVPCaps_OversampledVBI = $0800;

     { Indicates that the video port can write data directly to system
       memory }
      DDVPCaps_SystemMemory = $01000;

     { Indicates that the VBI and video portions of the video stream can
       be controlled by an independent processes. }
      DDVPCaps_VBIAndVideoIndependent = $02000;

     { Indicates that the video port contains high quality hardware
       de-interlacing hardware that should be used instead of the
       bob/weave algorithms. }
      DDVPCaps_HardwareDeinterlace = $04000;

(***************************************

  VideoPort TDDVideoPortDesc Fx.

***************************************)

     { Limited cropping is available to crop out the vertical interval data. }
      DDVPFx_CropTopData = $01;

     { Incoming data can be cropped in the X direction before it is written
       to the surface. }
      DDVPFx_CropX = $02;

     { Incoming data can be cropped in the Y direction before it is written
       to the surface. }
      DDVPFx_CropY = $04;

     { Supports interleaving interlaced fields in memory. }
      DDVPFx_Interleave = $08;

     { Supports mirroring left to right as the video data is written
       into the frame buffer. }
      DDVPFx_MirrorLeftRight = $010;

     { Supports mirroring top to bottom as the video data is written
       into the frame buffer. }
      DDVPFx_MirrorUpDown = $020;

     { Data can be arbitrarily shrunk in the X direction before it
       is written to the surface. }
      DDVPFx_PreshrinkX = $040;

     { Data can be arbitrarily shrunk in the Y direction before it
       is written to the surface. }
      DDVPFx_PreshrinkY = $080;

     { Data can be binary shrunk (1/2, 1/4, 1/8, etc.) in the X
       direction before it is written to the surface. }
      DDVPFx_PreshrinkXB = $0100;

     { Data can be binary shrunk (1/2, 1/4, 1/8, etc.) in the Y
       direction before it is written to the surface. }
      DDVPFx_PreshrinkYB = $0200;

     { Data can be shrunk in increments of 1/x in the X direction
       (where X is specified in the TDDVideoPortCaps.dwPreshrinkXStep)
       before it is written to the surface. }
      DDVPFx_PreshrinkXS = $0400;

     { Data can be shrunk in increments of 1/x in the Y direction
       (where X is specified in the TDDVideoPortCaps.dwPreshrinkYStep)
       before it is written to the surface. }
      DDVPFx_PreshrinkYS = $0800;

     { Data can be arbitrarily stretched in the X direction before
       it is written to the surface. }
      DDVPFx_PREStretchX = $01000;

     { Data can be arbitrarily stretched in the Y direction before
       it is written to the surface. }
      DDVPFx_PREStretchY = $02000;

     { Data can be integer stretched in the X direction before it is
       written to the surface. }
      DDVPFx_PREStretchXN = $04000;

     { Data can be integer stretched in the Y direction before it is
       written to the surface. }
      DDVPFx_PREStretchYN = $08000;

     { Indicates that data within the vertical blanking interval can
       be converted independently of the remaining video data. }
      DDVPFx_VBIConvert = $010000;

     { Indicates that scaling can be disabled for data within the
       vertical blanking interval. }
      DDVPFx_VBINoScale = $020000;

     { Indicates that the video data can ignore the left and right
       cropping coordinates when cropping oversampled VBI data. }
      DDVPFx_IgnoreVBixCrop = $040000;

     { Indicates that interleaving can be disabled for data within the
       vertical blanking interval. }
      DDVPFx_VBINoInterleave = $080000;

(***************************************

  VideoPort TDDVideoPortInfo flags.

***************************************)

     { Perform automatic flipping.   Auto-flipping is performed between
       the overlay surface that was attached to the video port using
       IDirectDrawVideoPort::AttachSurface and the overlay surfaces that
       are attached to the surface via the IDirectDrawSurface::AttachSurface
       method.  The flip order is the order in which the overlay surfaces
       were attached }
      DDVP_AutoFlip = $01;

     { Perform conversion using the ddpfOutputFormat information }
      DDVP_Convert = $02;

     { Perform cropping using the specified rectangle }
      DDVP_Crop = $04;

     { Indicates that interlaced fields should be interleaved in memory }
      DDVP_Interleave = $08;

     { Indicates that the data should be mirrored left to right as it's
       written into the frame buffer }
      DDVP_MirrorLeftRight = $010;

     { Indicates that the data should be mirrored top to bottom as it's
       written into the frame buffer }
      DDVP_MirrorUpDown = $020;

     { Perform pre-scaling/zooming based on the pre-scale parameters }
      DDVP_Prescale = $040;

     { Ignore input of even fields }
      DDVP_SkipEvenFields = $080;

     { Ignore input of odd fields }
      DDVP_SkipOddFields = $0100;

     { Drive the graphics VSyncs using the video port VYSNCs }
      DDVP_SyncMaster = $0200;

     { The ddpfVBIOutputFormatFormat member contains data that should be
       used to convert the data within the vertical blanking interval }
      DDVP_VBIConvert = $0400;

     { Indicates that data within the vertical blanking interval
       should not be scaled }
      DDVP_VBINoScale = $0800;

     { Indicates that these bob/weave decisions should not be overriden
       by other interfaces }
      DDVP_OverrideBOBWeave = $01000;

     { Indicates that the video data should ignore the left and right
       cropping coordinates when cropping the VBI data }
      DDVP_IgnoreVBixCrop = $02000;

     { Indicates that interleaving can be disabled for data within the
       vertical blanking interval }
      DDVP_VBINoInterleave = $04000;

     { Indicates that the video port should use the hardware de-interlacing
       hardware }
      DDVP_HardwareDeinterlace = $08000;

(***************************************

  DirectDrawVideoPort GetInputFormat/GetOutputFormat flags.

***************************************)

     { Return formats for the video data }
      DDVPFormat_Video = $01;

     { Return formats for the VBI data }
      DDVPFormat_VBI = $02;

(***************************************

  DirectDrawVideoPort SetTargetSurface flags.

***************************************)

     { Surface should receive video data (and VBI data if a surface
       is not explicitly attached for that purpose) }
      DDVPTarget_Video = $01;

     { Surface should receive VBI data }
      DDVPTarget_VBI = $02;

(***************************************

  DirectDrawVideoPort WaitForSync flags.

***************************************)

     { Waits until the beginning of the next VSync }
      DDVPWait_Begin = $01;

     { Waits until the end of the next/current VSync }
      DDVPWait_End = $02;

     { Waits until the beginning of the specified line }
      DDVPWait_Line = $03;

(***************************************

  DirectDrawVideoPort Flip flags.

***************************************)

     { Flips the normal video surface }
      DDVPFlip_Video = $01;

     { Flips the VBI surface }
      DDVPFlip_VBI = $02;

(*************************************************

  DirectDrawVideoPort GetVideoSignalStatus values.

*************************************************)

     { No video signal is present at the video port }
      DDVPSQ_NoSignal = $01;

     { A valid video signal is present at the video port }
      DDVPSQ_SignalOk = $02;

(***************************************

  VideoPortBandwidth flags.

***************************************)

     { The specified height/width refer to the size of the video port data
       written into memory, after prescaling has occured }
      DDVPB_VideoPort = $01;

     { The specified height/width refer to the source size of the overlay }
      DDVPB_Overlay = $02;

     { This is a query for the device to return which caps this device
       requires }
      DDVPB_Type = $04;

(***************************************

  VideoPortBandwidth Caps.

***************************************)

     { The bandwidth for this device is dependant on the overlay source size }
      DDVPBCaps_Source = $01;

     { The bandwidth for this device is dependant on the overlay destination size. }
      DDVPBCaps_Destination = $02;

(***************************************

  DDVideoPortContainer CreateVideoPort flags.

***************************************)

     { The process only wants to control the VBI portion of the video
       stream. }
      DDVPCreate_VBIOnly = $01;

     { The process only wants to control the non-VBI (video) portion of
       the video stream. }
      DDVPCreate_VideoOnly = $02;

(***************************************

  DDVideoPortStatus flags.

***************************************)

     { The video port interface is only controlling the VBI portion of the video stream }
      DDVPSTATUS_VBIOnly = $01;

     { The video port interface is only controlling the video portion of the video stream }
      DDVPSTATUS_VideoOnly = $02;

    Type
     { API's }
     {$IfDef SpeedPascal}
      TDDEnumVideoCallback = Function( lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer ): HResult; APIEntry;
     {$Else}
     {$IfDef VirtualPascal}
     {&StdCall+}
      TDDEnumVideoCallback = Function( lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer ): HResult;
     {&StdCall-}
     {$Else}
     {$IfDef FreePascal}
      TDDEnumVideoCallback = Function( lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer ): HResult; StdCall;
     {$Else}
     {$IfDef Delphi}
      TDDEnumVideoCallback = Function( lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer ): HResult; StdCall;
     {$Else}
      Not yet implemented.
     {$EndIf} {D}
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}
     { INTERACES FOLLOW:
         IDirectDrawVideoPort
         IVideoPort }

     { IDirectDrawVideoPort }
      IDirectDrawVideoPort = ^IDirectDrawVideoPort_Interface;
      IDirectDrawVideoPort_Interface = ^IDirectDrawVideoPort_Structure;
      IDirectDrawVideoPort_Structure = packed Record
                                        { IDirectDrawVideoPort methods }
                                        {$IfDef SpeedPascal}
                                         QueryInterface: Function( idd: IDirectDrawVideoPort; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                         AddRef: Function( idd: IDirectDrawVideoPort ): LongInt; APIEntry;
                                         Release: Function( idd: IDirectDrawVideoPort ): LongInt; APIEntry;
                                         Flip: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult; APIEntry;
                                         GetBandwidthInfo: Function( idd: IDirectDrawVideoPort; Var lpddpfFormat: TDDPixelFormat; dwWidth, dwHeight, dwFlags: DWord; Var lpBandwidth: TDDVideoPortBandWidth ): HResult; APIEntry;
                                         GetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl): HResult; APIEntry;
                                         GetInputFormats: Function( idd: IDirectDrawVideoPort; Var lpNumFormats: DWord; Var lpFormats: TDDPixelFormat; dwFlags: DWord): HResult; APIEntry;
                                         GetOutputFormats: Function( idd: IDirectDrawVideoPort; Var lpInputFormat: TDDPixelFormat; Var lpNumFormats: DWord; lpFormats: PDDPixelFormat; dwFlags: DWord ): HResult; APIEntry;
                                         GetFieldPolarity: Function( idd: IDirectDrawVideoPort; Var lpbVideoField: BOOL ): HResult; APIEntry;
                                         GetVideoLine: Function( idd: IDirectDrawVideoPort; Var lpdwLine :DWord ): HResult; APIEntry;
                                         GetVideoSignalStatus: Function( idd: IDirectDrawVideoPort; varlpdwStatus: DWord ): HResult; APIEntry;
                                         SetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl ): HResult; APIEntry;
                                         SetTargetSurface: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult; APIEntry;
                                         StartVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo ): HResult; APIEntry;
                                         StopVideo: Function( idd: IDirectDrawVideoPort ): HResult; APIEntry;
                                         UpdateVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo): HResult; APIEntry;
                                         WaitForSync: Function( idd: IDirectDrawVideoPort; dwFlags: DWord; dwLine: DWord; dwTimeout: DWord): HResult; APIEntry;
                                        {$Else}
                                        {$IfDef VirtualPascal}
                                        {&StdCall+}
                                         QueryInterface: Function( idd: IDirectDrawVideoPort; Const IID: TGUID; Var obj ): HResult;
                                         AddRef: Function( idd: IDirectDrawVideoPort ): LongInt;
                                         Release: Function( idd: IDirectDrawVideoPort ): LongInt;
                                         Flip: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult;
                                         GetBandwidthInfo: Function( idd: IDirectDrawVideoPort; Var lpddpfFormat: TDDPixelFormat; dwWidth, dwHeight, dwFlags: DWord; Var lpBandwidth: TDDVideoPortBandWidth ): HResult;
                                         GetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl): HResult;
                                         GetInputFormats: Function( idd: IDirectDrawVideoPort; Var lpNumFormats: DWord; Var lpFormats: TDDPixelFormat; dwFlags: DWord): HResult;
                                         GetOutputFormats: Function( idd: IDirectDrawVideoPort; Var lpInputFormat: TDDPixelFormat; Var lpNumFormats: DWord; lpFormats: PDDPixelFormat; dwFlags: DWord ): HResult;
                                         GetFieldPolarity: Function( idd: IDirectDrawVideoPort; Var lpbVideoField: BOOL ): HResult;
                                         GetVideoLine: Function( idd: IDirectDrawVideoPort; Var lpdwLine :DWord ): HResult;
                                         GetVideoSignalStatus: Function( idd: IDirectDrawVideoPort; varlpdwStatus: DWord ): HResult;
                                         SetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl ): HResult;
                                         SetTargetSurface: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult;
                                         StartVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo ): HResult;
                                         StopVideo: Function( idd: IDirectDrawVideoPort ): HResult;
                                         UpdateVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo): HResult;
                                         WaitForSync: Function( idd: IDirectDrawVideoPort; dwFlags: DWord; dwLine: DWord; dwTimeout: DWord): HResult;
                                        {&StdCall-}
                                        {$Else}
                                        {$IfDef FreePascal}
                                         QueryInterface: Function( idd: IDirectDrawVideoPort; Const IID: TGUID; Var obj ): HResult; StdCall;
                                         AddRef: Function( idd: IDirectDrawVideoPort ): LongInt; StdCall;
                                         Release: Function( idd: IDirectDrawVideoPort ): LongInt; StdCall;
                                         Flip: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                         GetBandwidthInfo: Function( idd: IDirectDrawVideoPort; Var lpddpfFormat: TDDPixelFormat; dwWidth, dwHeight, dwFlags: DWord; Var lpBandwidth: TDDVideoPortBandWidth ): HResult; StdCall;
                                         GetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl): HResult; StdCall;
                                         GetInputFormats: Function( idd: IDirectDrawVideoPort; Var lpNumFormats: DWord; Var lpFormats: TDDPixelFormat; dwFlags: DWord): HResult; StdCall;
                                         GetOutputFormats: Function( idd: IDirectDrawVideoPort; Var lpInputFormat: TDDPixelFormat; Var lpNumFormats: DWord; lpFormats: PDDPixelFormat; dwFlags: DWord ): HResult; StdCall;
                                         GetFieldPolarity: Function( idd: IDirectDrawVideoPort; Var lpbVideoField: BOOL ): HResult; StdCall;
                                         GetVideoLine: Function( idd: IDirectDrawVideoPort; Var lpdwLine :DWord ): HResult; StdCall;
                                         GetVideoSignalStatus: Function( idd: IDirectDrawVideoPort; varlpdwStatus: DWord ): HResult; StdCall;
                                         SetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl ): HResult; StdCall;
                                         SetTargetSurface: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                         StartVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo ): HResult; StdCall;
                                         StopVideo: Function( idd: IDirectDrawVideoPort ): HResult; StdCall;
                                         UpdateVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo): HResult; StdCall;
                                         WaitForSync: Function( idd: IDirectDrawVideoPort; dwFlags: DWord; dwLine: DWord; dwTimeout: DWord): HResult; StdCall;
                                        {$Else}
                                        {$IfDef Delphi}
                                         QueryInterface: Function( idd: IDirectDrawVideoPort; Const IID: TGUID; Var obj ): HResult; StdCall;
                                         AddRef: Function( idd: IDirectDrawVideoPort ): LongInt; StdCall;
                                         Release: Function( idd: IDirectDrawVideoPort ): LongInt; StdCall;
                                         Flip: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                         GetBandwidthInfo: Function( idd: IDirectDrawVideoPort; Var lpddpfFormat: TDDPixelFormat; dwWidth, dwHeight, dwFlags: DWord; Var lpBandwidth: TDDVideoPortBandWidth ): HResult; StdCall;
                                         GetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl): HResult; StdCall;
                                         GetInputFormats: Function( idd: IDirectDrawVideoPort; Var lpNumFormats: DWord; Var lpFormats: TDDPixelFormat; dwFlags: DWord): HResult; StdCall;
                                         GetOutputFormats: Function( idd: IDirectDrawVideoPort; Var lpInputFormat: TDDPixelFormat; Var lpNumFormats: DWord; lpFormats: PDDPixelFormat; dwFlags: DWord ): HResult; StdCall;
                                         GetFieldPolarity: Function( idd: IDirectDrawVideoPort; Var lpbVideoField: BOOL ): HResult; StdCall;
                                         GetVideoLine: Function( idd: IDirectDrawVideoPort; Var lpdwLine :DWord ): HResult; StdCall;
                                         GetVideoSignalStatus: Function( idd: IDirectDrawVideoPort; varlpdwStatus: DWord ): HResult; StdCall;
                                         SetColorControls: Function( idd: IDirectDrawVideoPort; Var lpColorControl: TDDColorControl ): HResult; StdCall;
                                         SetTargetSurface: Function( idd: IDirectDrawVideoPort; lpDDSurface: IDirectDrawSurface; dwFlags: DWord ): HResult; StdCall;
                                         StartVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo ): HResult; StdCall;
                                         StopVideo: Function( idd: IDirectDrawVideoPort ): HResult; StdCall;
                                         UpdateVideo: Function( idd: IDirectDrawVideoPort; Var lpVideoInfo: TDDVideoPortInfo): HResult; StdCall;
                                         WaitForSync: Function( idd: IDirectDrawVideoPort; dwFlags: DWord; dwLine: DWord; dwTimeout: DWord): HResult; StdCall;
                                        {$Else}
                                         Not yet implemented.
                                        {$EndIf} {D}
                                        {$EndIf} {FP}
                                        {$EndIf} {VP}
                                        {$EndIf} {SP}
                                       End;

     { IDirectDrawVideoPortContainer }
      IDDVideoPortContainer = ^IDDVideoPortContainer_Interface;
      IDDVideoPortContainer_Interface = ^IDDVideoPortContainer_Structure;
      IDDVideoPortContainer_Structure = packed Record
                                         { IDDVideoPortContainer methods }
                                         {$IfDef SpeedPascal}
                                          QueryInterface: Function( idd: IDDVideoPortContainer; Const IID: TGUID; Var obj ): HResult; APIEntry;
                                          AddRef: Function( idd: IDDVideoPortContainer ): Longint; APIEntry;
                                          Release: Function( idd: IDDVideoPortContainer ): Longint; APIEntry;
                                          CreateVideoPort: Function( idd: IDDVideoPortContainer; dwFlags: DWord; Var lpTDDVideoPortDesc: TDDVideoPortDesc; Var lplpDDVideoPort: IDirectDrawVideoPort; pUnkOuter: IUnknown ): HResult; APIEntry;
                                          EnumVideoPorts: Function( idd: IDDVideoPortContainer; dwFlags: DWord; lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer; lpEnumVideoCallback: TDDEnumVideoCallback ): HResult; APIEntry;
                                          GetVideoPortConnectInfo: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpNumEntries: DWord; lpConnectInfo: PDDVideoPortConnect ): HResult; APIEntry;
                                          QueryVideoPortStatus: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpVPStatus: TDDVideoPortStatus ): HResult; APIEntry;
                                         {$Else}
                                         {$IfDef VirtualPascal}
                                         {&StdCall+}
                                          QueryInterface: Function( idd: IDDVideoPortContainer; Const IID: TGUID; Var obj ): HResult;
                                          AddRef: Function( idd: IDDVideoPortContainer ): Longint;
                                          Release: Function( idd: IDDVideoPortContainer ): Longint;
                                          CreateVideoPort: Function( idd: IDDVideoPortContainer; dwFlags: DWord; Var lpTDDVideoPortDesc: TDDVideoPortDesc; Var lplpDDVideoPort: IDirectDrawVideoPort; pUnkOuter: IUnknown ): HResult;
                                          EnumVideoPorts: Function( idd: IDDVideoPortContainer; dwFlags: DWord; lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer; lpEnumVideoCallback: TDDEnumVideoCallback ): HResult;
                                          GetVideoPortConnectInfo: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpNumEntries: DWord; lpConnectInfo: PDDVideoPortConnect ): HResult;
                                          QueryVideoPortStatus: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpVPStatus: TDDVideoPortStatus ): HResult;
                                         {&StdCall-}
                                         {$Else}
                                         {$IfDef FreePascal}
                                          QueryInterface: Function( idd: IDDVideoPortContainer; Const IID: TGUID; Var obj ): HResult; StdCall;
                                          AddRef: Function( idd: IDDVideoPortContainer ): Longint; StdCall;
                                          Release: Function( idd: IDDVideoPortContainer ): Longint; StdCall;
                                          CreateVideoPort: Function( idd: IDDVideoPortContainer; dwFlags: DWord; Var lpTDDVideoPortDesc: TDDVideoPortDesc; Var lplpDDVideoPort: IDirectDrawVideoPort; pUnkOuter: IUnknown ): HResult; StdCall;
                                          EnumVideoPorts: Function( idd: IDDVideoPortContainer; dwFlags: DWord; lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer; lpEnumVideoCallback: TDDEnumVideoCallback ): HResult; StdCall;
                                          GetVideoPortConnectInfo: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpNumEntries: DWord; lpConnectInfo: PDDVideoPortConnect ): HResult; StdCall;
                                          QueryVideoPortStatus: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpVPStatus: TDDVideoPortStatus ): HResult; StdCall;
                                         {$Else}
                                         {$IfDef Delphi}
                                          QueryInterface: Function( idd: IDDVideoPortContainer; Const IID: TGUID; Var obj ): HResult; StdCall;
                                          AddRef: Function( idd: IDDVideoPortContainer ): Longint; StdCall;
                                          Release: Function( idd: IDDVideoPortContainer ): Longint; StdCall;
                                          CreateVideoPort: Function( idd: IDDVideoPortContainer; dwFlags: DWord; Var lpTDDVideoPortDesc: TDDVideoPortDesc; Var lplpDDVideoPort: IDirectDrawVideoPort; pUnkOuter: IUnknown ): HResult; StdCall;
                                          EnumVideoPorts: Function( idd: IDDVideoPortContainer; dwFlags: DWord; lpTDDVideoPortCaps: PDDVideoPortCaps; lpContext: Pointer; lpEnumVideoCallback: TDDEnumVideoCallback ): HResult; StdCall;
                                          GetVideoPortConnectInfo: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpNumEntries: DWord; lpConnectInfo: PDDVideoPortConnect ): HResult; StdCall;
                                          QueryVideoPortStatus: Function( idd: IDDVideoPortContainer; dwPortId: DWord; Var lpVPStatus: TDDVideoPortStatus ): HResult; StdCall;
                                         {$Else}
                                          Not yet implemented.
                                         {$EndIf} {D}
                                         {$EndIf} {FP}
                                         {$EndIf} {VP}
                                         {$EndIf} {SP}
                                        End;
     { IID_IDDVideoPortContainer = IDDVideoPortContainer; }
     { IID_IDirectDrawVideoPort = IDirectDrawVideoPort; }

    Const
      IID_IDirectDrawVideoPort: TGUID = ( D1:$B36D93E0; D2:$2B43; D3:$11CF; D4:( $A2, $DE, $0, $AA, $0, $B9, $33, $56 ) );
      IID_IDDVideoPortContainer: TGUID = ( D1:$6C142760; D2:$A733; D3:$11CE; D4:( $A5, $21, $0, $20, $AF, $0B, $E5, $60 ) );

{----------------------------------------------------------------------------}

  Implementation

   { Allows for generation of tracing code }
    {$UnDef Trace}
    {$Define noTrace}

   { Allows generation of additional debugging code }
    {$Define noErrorDialog}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
     {$IfDef ErrorDialog}
      ErrorBse,
     {$EndIf}
      ECodes;

    Var
      Old_Exit_Procedure: Pointer;
     { Holds the tracing file information }
     {$IfDef Trace}
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get WHQL year.

    As previously defined.

***************************************)

    Function Get_WHQL_Year( dwWHQLLevel: DWord ): DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_WHQL_Year starting' );
       {$EndIf}
        Get_Whql_Year := dwWHQLLevel div $10000;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_WHQL_Year finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get WHQL Month.

    As previously defined.

***************************************)

    Function Get_WHQL_Month( dwWHQLLevel: DWord ): DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_WHQL_Month starting' );
       {$EndIf}
        Get_Whql_Month := ( dwWHQLLevel div $100 ) and $0ff;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_WHQL_Month finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Get WHQL Day.

    As previously defined.

***************************************)

    Function Get_WHQL_Day( dwWHQLLevel: DWord ): DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_WHQL_Day starting' );
       {$EndIf}
        Get_whql_Day := dwWHQLLevel and $ff;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Get_WHQL_Day finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Make four CC.

    As previously defined.

***************************************)

    Function MakeFourCC( Ch0, Ch1, Ch2, Ch3: Char ): DWord;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MakeFourCC starting' );
       {$EndIf}
        MakeFourCC := DWord( byte( ch0 ) shl 0 ) or
                      DWord( byte( ch1 ) shl 8 ) or
                      DWord( byte( ch2 ) shl 16 ) or
                      DWord( byte( ch3 ) shl 24 );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'MakeFourCC finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  DirectDraw Error String.

    As previously defined.

***************************************)

    Function DDErrorString( Value: HResult ): String;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DDErrorString starting' );
       {$EndIf}
        Case Value of
          DD_OK:
            DDErrorString := 'The request completed successfully.';
          DDErr_AlreadyInitialized:
            DDErrorString := 'This object is already initialized.';
          DDErr_BltFastCantClip:
            DDErrorString := ' if a clipper object is attached to the source surface passed into a BltFast call.';
          DDErr_CanNotAttachSurface:
            DDErrorString := 'This surface can not be attached to the requested surface.';
          DDErr_CanNotDetachSurface:
            DDErrorString := 'This surface can not be detached from the requested surface.';
          DDErr_CantCreateDC:
            DDErrorString := 'Windows can not create any more DCs.';
          DDErr_CantDuplicate:
            DDErrorString := 'Cannot duplicate primary & 3D surfaces, or surfaces that are implicitly created.';
          DDErr_ClipperIsUsingHWnd:
            DDErrorString := 'An attempt was made to set a cliplist for a clipper object that is already monitoring an hwnd.';
          DDErr_ColorKeyNotSet:
            DDErrorString := 'No src color key specified for this operation.';
          DDErr_CurrentlyNotAvail:
            DDErrorString := 'Support is currently not available.';
          DDErr_DirectDrawAlreadyCreated:
            DDErrorString := 'A DirectDraw object representing this driver has already been created for this process.';
          DDErr_Exception:
            DDErrorString := 'An exception was encountered while performing the requested operation.';
          DDErr_ExclusiveModeAlreadySet:
            DDErrorString := 'An attempt was made to set the cooperative level when it was already set to exclusive.';
          DDErr_Generic:
            DDErrorString := 'Generic failure.';
          DDErr_HeightAlign:
            DDErrorString := 'Height of rectangle provided is not a multiple of reqd alignment.';
          DDErr_HWndAlreadySet:
            DDErrorString := 'The CooperativeLevel HWnd has already been set. It can not be reset while the process has surfaces or palettes created.';
          DDErr_HWndSubclassed:
            DDErrorString := 'HWnd used by DirectDraw CooperativeLevel has been subclassed, this prevents DirectDraw from restoring state.';
          DDErr_ImplicitlyCreated:
            DDErrorString := 'This surface can not be restored because it is an implicitly created surface.';
          DDErr_IncompatiblePrimary:
            DDErrorString := 'Unable to match primary surface creation request with existing primary surface.';
          DDErr_InvalidCaps:
            DDErrorString := 'One or more of the caps bits passed to the callback are incorrect.';
          DDErr_InvalidClipList:
            DDErrorString := 'DirectDraw does not support the provided cliplist.';
          DDErr_InvalidDirectDrawGUID:
            DDErrorString := 'The GUID passed to DirectDrawCreate is not a valid DirectDraw driver identifier.';
          DDErr_InvalidMode:
            DDErrorString := 'DirectDraw does not support the requested mode.';
          DDErr_InvalidObject:
            DDErrorString := 'DirectDraw received a pointer that was an invalid DirectDraw object.';
          DDErr_InvalidParams:
            DDErrorString := 'One or more of the parameters passed to the function are incorrect.';
          DDErr_InvalidPixelFormat:
            DDErrorString := 'The pixel format was invalid as specified.';
          DDErr_InvalidPosition:
            DDErrorString := 'Returned when the position of the overlay on the destination is no longer legal for that destination.';
          DDErr_InvalidRect:
            DDErrorString := 'Rectangle provided was invalid.';
          DDErr_LockedSurfaces:
            DDErrorString := 'Operation could not be carried out because one or more surfaces are locked.';
          DDErr_No3D:
            DDErrorString := 'There is no 3D present.';
          DDErr_NOAlphaHW:
            DDErrorString := 'Operation could not be carried out because there is no alpha accleration hardware present or available.';
          DDErr_NOBltHW:
            DDErrorString := 'No blitter hardware present.';
          DDErr_NOClipList:
            DDErrorString := 'No cliplist available.';
          DDErr_NOClipperAttached:
            DDErrorString := 'No clipper object attached to surface object.';
          DDErr_NoColorConvHW:
            DDErrorString := 'Operation could not be carried out because there is no color conversion hardware present or available.';
          DDErr_NoColorKey:
            DDErrorString := 'Surface does not currently have a color key';
          DDErr_NoColorKeyHW:
            DDErrorString := 'Operation could not be carried out because there is no hardware support of the destination color key.';
          DDErr_NoCooperativeLevelSet:
            DDErrorString := 'Create function called without DirectDraw object method SetCooperativeLevel being called.';
          DDErr_NoDC:
            DDErrorString := 'No DC was ever created for this surface.';
          DDErr_NoDDRopsHW:
            DDErrorString := 'No DirectDraw ROP hardware.';
          DDErr_NoDirectDrawHW:
            DDErrorString := 'A hardware-only DirectDraw object creation was attempted but the driver did not support any hardware.';
          DDErr_NoEmulation:
            DDErrorString := 'Software emulation not available.';
          DDErr_NoExclusiveMODE:
            DDErrorString := 'Operation requires the application to have exclusive mode but the application does not have exclusive mode.';
          DDErr_NoFlipHW:
            DDErrorString := 'Flipping visible surfaces is not supported.';
          DDErr_NoGDI:
            DDErrorString := 'There is no GDI present.';
          DDErr_NoHWnd:
            DDErrorString := 'Clipper notification requires an HWnd or no HWnd has previously been set as the CooperativeLevel HWnd.';
          DDErr_NoMirrorHW:
            DDErrorString := 'Operation could not be carried out because there is no hardware present or available.';
          DDErr_NoOverlayDest:
            DDErrorString := 'Returned when GetOverlayPosition is called on an overlay that UpdateOverlay has never been called on to establish a destination.';
          DDErr_NoOverlayHW:
            DDErrorString := 'Operation could not be carried out because there is no overlay hardware present or available.';
          DDErr_NoPaletteAttached:
            DDErrorString := 'No palette object attached to this surface.';
          DDErr_NoPaletteHW:
            DDErrorString := 'No hardware support for 16 or 256 color palettes.';
          DDErr_NoRasterOpHW:
            DDErrorString := 'Operation could not be carried out because there is no appropriate raster op hardware present or available.';
          DDErr_NoRotationHW:
            DDErrorString := 'Operation could not be carried out because there is no rotation hardware present or available.';
          DDErr_NoStretchHW:
            DDErrorString := 'Operation could not be carried out because there is no hardware support for stretching.';
          DDErr_Not4BitColor:
            DDErrorString := 'DirectDrawSurface is not in 4 bit color palette and the requested operation requires 4 bit color palette.';
          DDErr_Not4BitColorIndex:
            DDErrorString := 'DirectDrawSurface is not in 4 bit color index palette and the requested operation requires 4 bit color index palette.';
          DDErr_Not8BitColor:
            DDErrorString := 'DirectDrawSurface is not in 8 bit color mode and the requested operation requires 8 bit color.';
          DDErr_NotAOverlaySurface:
            DDErrorString := 'Returned when an overlay member is called for a non-overlay surface.';
          DDErr_NoTextureHW:
            DDErrorString := 'Operation could not be carried out because there is no texture mapping hardware present or available.';
          DDErr_NotFlippable:
            DDErrorString := 'An attempt has been made to flip a surface that is not flippable.';
          DDErr_NotFound:
            DDErrorString := 'Requested item was not found.';
          DDErr_NotLocked:
            DDErrorString := 'Surface was not locked.  An attempt to unlock a surface that was not locked at all, or by this process, has been attempted.';
          DDErr_NotPalettized:
            DDErrorString := 'The surface being used is not a palette-based surface.';
          DDErr_NoVSyncHW:
            DDErrorString := 'Operation could not be carried out because there is no hardware support for vertical blank synchronized operations.';
          DDErr_NoZBufferHW:
            DDErrorString := 'Operation could not be carried out because there is no hardware support for zbuffer blitting.';
          DDErr_NoZOverlayHW:
            DDErrorString := 'Overlay surfaces could not be z layered based on their BltOrder because the hardware does not support z layering of overlays.';
          DDErr_OutOfCaps:
            DDErrorString := 'The hardware needed for the requested operation has already been allocated.';
          DDErr_OutOfMemory:
            DDErrorString := 'DirectDraw does not have enough memory to perform the operation.';
          DDErr_OutOfVideoMemory:
            DDErrorString := 'DirectDraw does not have enough memory to perform the operation.';
          DDErr_OverlayCantClip:
            DDErrorString := 'The hardware does not support clipped overlays.';
          DDErr_OverlayColorKeyOnlyOneActive:
            DDErrorString := 'Can only have ony color key active at one time for overlays.';
          DDErr_OverlayNotVisible:
            DDErrorString := 'Returned when GetOverlayPosition is called on a hidden overlay.';
          DDErr_PaletteBusy:
            DDErrorString := 'Access to this palette is being refused because the palette is already locked by another thread.';
          DDErr_PrimarySurfaceAlreadyExists:
            DDErrorString := 'This process already has created a primary surface.';
          DDErr_RegionTooSmall:
            DDErrorString := 'Region passed to Clipper::GetClipList is too small.';
          DDErr_SurfaceAlreadyAttached:
            DDErrorString := 'This surface is already attached to the surface it is being attached to.';
          DDErr_SurfaceAlreadyDependent:
            DDErrorString := 'This surface is already a dependency of the surface it is being made a dependency of.';
          DDErr_SurfaceBusy:
            DDErrorString := 'Access to this surface is being refused because the surface is already locked by another thread.';
          DDErr_SurfaceIsObscured:
            DDErrorString := 'Access to surface refused because the surface is obscured.';
          DDErr_SurfaceLost:
            DDErrorString := 'Access to this surface is being refused because the surface memory is gone. The DirectDrawSurface object representing this surface should have Restore called on it.';
          DDErr_SurfaceNotAttached:
            DDErrorString := 'The requested surface is not attached.';
          DDErr_TooBigHeight:
            DDErrorString := 'Height requested by DirectDraw is too large.';
          DDErr_TooBigSize:
            DDErrorString := 'Size requested by DirectDraw is too large, but the individual height and width are OK.';
          DDErr_TooBigWidth:
            DDErrorString := 'Width requested by DirectDraw is too large.';
          DDErr_Unsupported:
            DDErrorString := 'Action not supported.';
          DDErr_UnsupportedFormat:
            DDErrorString := 'FourCC format requested is unsupported by DirectDraw.';
          DDErr_UnsupportedMask:
            DDErrorString := 'Bitmask in the pixel format requested is unsupported by DirectDraw.';
          DDErr_VerticalBlankInProgress:
            DDErrorString := 'Vertical blank is in progress.';
          DDErr_WasStillDrawing:
            DDErrorString := 'Informs DirectDraw that the previous Blt which is transfering information to or from this Surface is incomplete.';
          DDErr_WrongMode:
            DDErrorString := 'This surface can not be restored because it was created in a different mode.';
          DDErr_XAlign:
            DDErrorString := 'Rectangle provided was not horizontally aligned on required boundary.';
         { new }
          DDErr_OverlappingRects:
            DDErrorString := 'Operation could not be carried out because the source and destination rectangles are on the same surface and overlap each other.';
          DDErr_InvalidStream:
            DDErrorString := 'The specified stream contains invalid data';
          DDErr_UnsupportedMode:
            DDErrorString := 'The display is currently in an unsupported mode';
          DDErr_NoMipmapHW:
            DDErrorString := 'Operation could not be carried out because there is no mip-map texture mapping hardware present or available.';
          DDErr_InvalidSurfaceType:
            DDErrorString := 'The requested action could not be performed because the surface was of the wrong type.';
          DDErr_NoOptimizeHW:
            DDErrorString := 'Device does not support optimized surfaces, therefore no video memory optimized surfaces';
          DDErr_NotLoaded:
            DDErrorString := 'Surface is an optimized surface, but has not yet been allocated any memory';
          DDErr_NoFocusWindow:
            DDErrorString := 'Attempt was made to create or set a device window without first setting the focus window';
          DDErr_DCAlreadyCreated:
            DDErrorString := 'A DC has already been returned for this surface. Only one DC can be retrieved per surface.';
          DDErr_NoNonLocalVidMem:
            DDErrorString := 'An attempt was made to allocate non-local video memory from a device that does not support non-local video memory.';
          DDErr_CantPageLock:
            DDErrorString := 'The attempt to page lock a surface failed.';
          DDErr_CantPageUnlock:
            DDErrorString := 'The attempt to page unlock a surface failed.';
          DDErr_NotPageLocked:
            DDErrorString := 'An attempt was made to page unlock a surface with no outstanding page locks.';
          DDErr_MoreData:
            DDErrorString := 'There is more data available than the specified buffer size could hold';
          DDErr_Expired:
            DDErrorString := 'The data has expired and is therefore no longer valid.';
          DDErr_VideoNotActive:
            DDErrorString := 'The video port is not active';
          DDErr_DeviceDoesntOwnSurface:
            DDErrorString := 'Surfaces created by one direct draw device cannot be used directly by another direct draw device.';
          DDErr_NotInitialized:
            DDErrorString := 'An attempt was made to invoke an interface member of a DirectDraw object created by CoCreateInstance() before it was initialized.';
          else
            DDErrorString := 'Unrecognized Error';
        End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DDErrorString finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  New exit procedure.

    This procedure is called after the
    program runs to clean up the unit
    code and deallocate any used
    resources.

***************************************)

    Procedure New_Exit_Procedure; Far;
      Begin
       { Restore old exit procedure }
        ExitProc := Old_Exit_Procedure;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'New_Exit_Procedure starting' );
       {$EndIf}
        If DDrawDLL <> 0
          then
            FreeLibrary( DDrawDLL );
       {$IfDef Trace}
        TWriteLn( Trace_File, 'New_Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Function:  Initialize.

    This Function initializes the Direct
    Draw system and variables.  It
    returns a error code if something
    fails.

***************************************)

    Function Initialize: DWord;
      Var
        Hold: Pointer;
        My_Error_Code: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
       { Initialize variables }
        Initialize := 0;
        DirectDrawEnumerateA := Nil;
        DirectDrawEnumerateW := Nil;
        DirectDrawEnumerateExA := Nil;
        DirectDrawEnumerateExW := Nil;
        DirectDrawCreate := Nil;
        DirectDrawCreateEx := Nil;
        DirectDrawCreateClipper := Nil;
       { Attempt to load the directdraw library }
        DDrawDLL := LoadLibrary( 'DDraw.dll' );
        If DDrawDLL = 0
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, LoadLibrary( DDraw.dll ) error', My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: LoadLibrary( DDraw ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       { Set up the exit code }
        Old_Exit_Procedure := ExitProc;
        ExitProc := @New_Exit_Procedure;
       { Attempt to load the DirectDraw enumerate ascii function }
        Hold := GetProcAddress( DDrawDLL, 'DirectDrawEnumerateA' );
        If Hold = Nil
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, GetProcAddress( DDrawDLL, DirectDrawEnumerateA ) error',
                           My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: GetProcAddress( DDrawLL, DirectDrawEnumerateA ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       {$IfNDef FreePascal}
        DirectDrawEnumerateA := Hold;
       {$Else}
        If SizeOf( DirectDrawEnumerateA ) <> SizeOf( Hold )
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: DirectDrawEnumerateA size error!' );
             {$EndIf}
              RunError( Invalid_Format );
            End;
        Pointer( DirectDrawEnumerateA ) := Hold;
       {$EndIf} {FP}
       { Attempt to load the DirectDraw enumerate unicode function }
        Hold := GetProcAddress( DDrawDLL, 'DirectDrawEnumerateW' );
        If Hold = Nil
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, GetProcAddress( DDrawDLL, DirectDrawEnumerateW ) error', My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: GetProcAddress( DDrawLL, DirectDrawEnumerateW ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       {$IfNDef FreePascal}
        DirectDrawEnumerateW := Hold;
       {$Else}
        If SizeOf( DirectDrawEnumerateW ) <> SizeOf( Hold )
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: DirectDrawEnumerateW size error' );
             {$EndIf}
              RunError( Invalid_Format );
            End;
        Pointer( DirectDrawEnumerateW ) := Hold;
       {$EndIf} {FP}
       { Attempt to load the DirectDraw enumerate Ex ascii function }
        Hold := GetProcAddress( DDrawDLL, 'DirectDrawEnumerateExA' );
        If Hold = Nil
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, GetProcAddress( DDrawDLL, DirectDrawEnumerateExA ) error', My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: GetProcAddress( DDrawLL, DirectDrawEnumerateExA ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       {$IfNDef FreePascal}
        DirectDrawEnumerateExA := Hold;
       {$Else}
        If SizeOf( DirectDrawEnumerateExA ) <> SizeOf( Hold )
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: DirectDrawEnumerateExA size error!' );
             {$EndIf}
              RunError( Invalid_Format );
            End;
        Pointer( DirectDrawEnumerateExA ) := Hold;
       {$EndIf} {FP}
       { Attempt to load the DirectDraw enumerate Ex unicode function }
        Hold := GetProcAddress( DDrawDLL, 'DirectDrawEnumerateExW' );
        If Hold = Nil
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, GetProcAddress( DDrawDLL, DirectDrawEnumerateExW ) error', My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: GetProcAddress( DDrawLL, DirectDrawEnumerateExW ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       {$IfNDef FreePascal}
        DirectDrawEnumerateExW := Hold;
       {$Else}
        If SizeOf( DirectDrawEnumerateExW ) <> SizeOf( Hold )
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: DirectDrawEnumerateExW size error!' );
             {$EndIf}
              RunError( Invalid_Format );
            End;
        Pointer( DirectDrawEnumerateExW ) := Hold;
       {$EndIf} {FP}
       { Attempt to load the DirectDraw create function }
        Hold := GetProcAddress( DDrawDLL, 'DirectDrawCreate' );
        If Hold = Nil
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, GetProcAddress( DDrawDLL, DirectDrawCreate ) error', My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: GetProcAddress( DDrawLL, DirectDrawCreate ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       {$IfNDef FreePascal}
        DirectDrawCreate := Hold;
       {$Else}
        If SizeOf( DirectDrawCreate ) <> SizeOf( Hold )
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: DirectDrawCreate size error!' );
             {$EndIf}
              RunError( Invalid_Format );
           End;
        Pointer( DirectDrawCreate ) := Hold;
       {$EndIf} {FP}
       { Attempt to load the DirectDraw create ex function }
        Hold := GetProcAddress( DDrawDLL, 'DirectDrawCreateEx' );
        If Hold = Nil
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, GetProcAddress( DDrawDLL, DirectDrawCreateEx ) error', My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: GetProcAddress( DDrawLL, DirectDrawCreateEx ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       {$IfNDef FreePascal}
        DirectDrawCreateEx := Hold;
       {$Else}
        If SizeOf( DirectDrawCreateEx ) <> SizeOf( Hold )
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: DirectDrawCreateEx invalid size!' );
             {$EndIf}
              RunError( Invalid_Format );
            End;
        Pointer( DirectDrawCreateEx ) := Hold;
       {$EndIf} {FP}
       { Attempt to load the DirectDraw create clipper function }
        Hold := GetProcAddress( DDrawDLL,'DirectDrawCreateClipper' );
        If Hold = Nil
          then
            Begin
              My_Error_Code := GetLastError;
             {$IfDef Trace}
              TWriteLnInt( Trace_File, 'Initialize exiting, GetProcAddress( DDrawDLL, DirectDrawCreateClipper ) error', My_Error_Code );
             {$EndIf}
              Beep( 1000, 100 );
             {$IfDef ErrorDialog}
              Error_Dialog( 'DDraw.Initialize: GetProcAddress( DDrawLL, DirectDrawCreateClipper ) error', My_Error_Code );
             {$EndIf}
              Initialize := My_Error_Code;
              Exit;
            End;
       {$IfNDef FreePascal}
        DirectDrawCreateClipper := Hold;
       {$Else}
        If SizeOf( DirectDrawCreateClipper ) <> SizeOf( Hold )
          then
            Begin
             {$IfDef Trace}
              TDone( Trace_File, 'Initialize: DirectDrawCreateClipper invalid size!' );
             {$EndIf}
              RunError( Invalid_Format );
            End;
        Pointer( DirectDrawCreateClipper ) := Hold;
       {$EndIf} {FP}
       {$IfDef UniCode}
        DirectDrawEnumerate := DirectDrawEnumerateW;
        DirectDrawEnumerateEx := DirectDrawEnumerateExW;
       {$Else}
        DirectDrawEnumerate := DirectDrawEnumerateA;
        DirectDrawEnumerateEx := DirectDrawEnumerateExA;
       {$EndIf} {UniCode}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit Main.

    Set up the trace file if necessary.
    Initialize the unit.

***************************************)

  Const
   {$IfDef Windows32}
    BltBatch_Size = 20;
    THandle_Size = 4;
    TRefGUID_Size = 4;
    SurfaceDesc_Size = 108;
    SurfaceDesc2_Size = 124;
    BltFX_Size = 100;
   {$EndIf}
   {$IfDef Windows64}
    BltBatch_Size = 40;
    THandle_Size = 8;
    TRefGUID_Size = 8;
    SurfaceDesc_Size = 120;
    SurfaceDesc2_Size = 136;
    BltFX_Size = 128;
   {$EndIf}

  Begin
   {$IfDef PTrace}
    WriteOut( 'DDraw starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'DDraw.Txt', 'Unit starting' );
   {$IfDef SpeedPascal}
    TWriteLn( Trace_File, ' - Compiled under SpeedPascal/2' );
   {$Else}
   {$IfDef VirtualPascal}
    TWriteLn( Trace_File, ' - Compiled under VirtualPascal' );
   {$Else}
   {$IfDef FreePascal}
    TWriteLn( Trace_File, ' - Compiled with FreePascal' );
   {$Else}
   {$IfDef Delphi}
    TWriteLn( Trace_File, ' - Compiled with Delphi' );
   {$Else}
    TWriteLn( Trace_File, ' - Compiled under unidentified compiler' );
   {$EndIf} {D}
   {$EndIf} {FP}
   {$EndIf} {VP}
   {$EndIf} {SP}
   {$EndIf} {Trace}
   { Check sizes }
    If SizeOf( AnsiChar ) <> 1
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, 'AnsiChar size is ', SizeOf( AnsiChar ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( WideChar ) <> 2
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, 'WideChar size is ', SizeOf( WideChar ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( HResult ) <> 4
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, 'HResult size is ', SizeOf( HResult ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TGUId ) <> 16
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TGUId size is ', SizeOf( TGUID ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TLargeInteger ) <> 8
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TLargeInteger size is ', SizeOf( TLargeInteger ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TRect ) <> 16
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TRect size is ', SizeOf( TRect ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( THandle ) <> THandle_Size
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' THandle size is ', SizeOf( THandle ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TRefGUID ) <> TRefGUID_Size
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TRefGUID size is ', SizeOf( TRefGUID ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDCaps_DX3 ) <> 316
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDCaps_Dx3 size is ', SizeOf( TDDCaps_Dx3 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDCaps_DX5 ) <> 364
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDCaps_Dx5 size is ', SizeOf( TDDCaps_Dx5 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDCaps_DX6 ) <> 380
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDCaps_Dx6 size is ', SizeOf( TDDCaps_Dx6 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDBltBatch ) <> BltBatch_Size
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDBltBatch size is ', SizeOf( TDDBltBatch ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDOverlayFx ) <> 56
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDOverlayFx size is ', SizeOf( TDDOverlayFx ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDGammaRamp ) <> 1536
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDGammaRamp size is ', SizeOf( TDDGammaRamp ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDDeviceIdentifier ) <> 1064
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDDeviceIdentifier size is ', SizeOf( TDDDeviceIdentifier ) );
         {$EndIf}
        End;
    If SizeOf( TDDDeviceIdentifier2 ) <> 1072
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDDeviceIdentifier2 size is ', SizeOf( TDDDeviceIdentifier2 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDSurfaceDesc_Dx5 ) <> SurfaceDesc_Size
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDSurfaceDesc_Dx5 size is ', SizeOf( TDDSurfaceDesc_Dx5 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDSurfaceDesc_Dx6 ) <> SurfaceDesc_Size
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDSurfaceDesc_Dx6 size is ', SizeOf( TDDSurfaceDesc_Dx6 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLnInt( Trace_File, ' TDDSurfaceDesc size is ', SizeOf( TDDSurfaceDesc ) );
   {$EndIf}
    If SizeOf( TDDSurfaceDesc2 ) <> SurfaceDesc2_Size
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDSurfaceDesc2 size is ', SizeOf( TDDSurfaceDesc2 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDARGB ) <> 4
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDARGB size is ', SizeOf( TDDARGB ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDRGBA ) <> 4
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDRGBA size is ', SizeOf( TDDRGBA ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDColorKey ) <> 8
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDColorKey size is ', SizeOf( TDDColorKey ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDBltFx ) <> BltFX_Size
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDBltFx size is ', SizeOf( TDDBltFx ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDSCaps ) <> 4
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDSCaps size is ', SizeOf( TDDSCaps ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDOSCaps ) <> 4
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDOSCaps size is ', SizeOf( TDDOSCaps ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDSCapsEx ) <> 12
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDSCapsEx size is ', SizeOf( TDDSCapsEx ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDSCaps2 ) <> 16
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDSCaps2 size is ', SizeOf( TDDSCaps2 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDPixelFormat ) <> 32
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDPixelFormat size is ', SizeOf( TDDPixelFormat ) );
          TWriteLnInt( Trace_File, ' TDDPixelFormat_Dx3 size is ', SizeOf( TDDPixelFormat_Dx3 ) );
          TWriteLnInt( Trace_File, ' TDDPixelFormat_Dx5 size is ', SizeOf( TDDPixelFormat_Dx5 ) );
          TWriteLnInt( Trace_File, ' TDDPixelFormat_Dx6 size is ', SizeOf( TDDPixelFormat_Dx6 ) );
          TWriteLnInt( Trace_File, ' TDDPixelFormat_Dx7 size is ', SizeOf( TDDPixelFormat_Dx7 ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDOptSurfaceDesc ) <> 48
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDOptSurfaceDesc size is ', SizeOf( TDDOptSurfaceDesc ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
    If SizeOf( TDDColorControl ) <> 40
      then
        Begin
         {$IfDef Trace}
          TWriteLnInt( Trace_File, ' TDDColorControl size is ', SizeOf( TDDColorControl ) );
         {$EndIf}
          RunError( Invalid_Structure );
        End;
   {$IfDef Trace}
    TWriteLnInt( Trace_File, ' IDirectDraw_Structure size is ', SizeOf( IDirectDraw_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDraw2_Structure size is ', SizeOf( IDirectDraw2_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDraw4_Structure size is ', SizeOf( IDirectDraw4_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDraw7_Structure size is ', SizeOf( IDirectDraw7_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawPalette_Structure size is ', SizeOf( IDirectDrawPalette_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawClipper_Structure size is ', SizeOf( IDirectDrawClipper_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawSurface_Structure size is ', SizeOf( IDirectDrawSurface_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawSurface2_Structure size is ', SizeOf( IDirectDrawSurface2_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawSurface3_Structure size is ', SizeOf( IDirectDrawSurface3_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawSurface4_Structure size is ', SizeOf( IDirectDrawSurface4_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawSurface7_Structure size is ', SizeOf( IDirectDrawSurface7_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawColorControl_Structure size is ', SizeOf( IDirectDrawColorControl_Structure ) );
    TWriteLnInt( Trace_File, ' IDirectDrawGammaControl_Structure size is ', SizeOf( IDirectDrawGammaControl_Structure ) );
    TWriteLn( Trace_File, '' );
    TWriteLnInt( Trace_File, ' TDDVideoPortCaps size is ', SizeOf( TDDVideoPortCaps ) );
    TWriteLnInt( Trace_File, ' TDDVideoPortDesc size is ', SizeOf( TDDVideoPortDesc ) );
    TWriteLnInt( Trace_File, ' TDDVideoPortInfo size is ', SizeOf( TDDVideoPortInfo ) );
    TWriteLnInt( Trace_File, ' TDDVideoPortStatus size is ', SizeOf( TDDVideoPortStatus ) );
    TWriteLnInt( Trace_File, ' TDDVideoPortConnect size is ', SizeOf( TDDVideoPortConnect ) );
    TWriteLnInt( Trace_File, ' TDDVideoPortBandWidth size is ', SizeOf( TDDVideoPortBandWidth ) );
    TWriteLnInt( Trace_File, ' IDirectDrawVideoPort_Structure size is ', SizeOf( IDirectDrawVideoPort_Structure ) );
    TWriteLnInt( Trace_File, ' IDDVideoPortContainer_Structure size is ', SizeOf( IDDVideoPortContainer_Structure ) );
   {$EndIf} {Trace}

   { Set up the direct draw system if possible }
    DirectDrawAvailable := Initialize = 0;

   {$IfDef Trace}
    TWriteLnBoolean( Trace_File, 'Unit started, result is ', DirectDrawAvailable );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'DDraw started' );
   {$EndIf}
  End.


