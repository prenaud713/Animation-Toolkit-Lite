(*****************************************************************************

  DIVE
    Unit version 1.01

  OS/2 2.1 Multimedia Extensions Display Engine API data structures

  Copyright (c) International Business Machines Corporation 1993, 1994
                          All Rights Reserved

  OS/2 Warp Multimedia Extensions Color space definitions

  Copyright (c) International Business Machines Corporation 1993, 1995
                          All Rights Reserved

  11-Nov-96: (J”rg) Translation of original C header files from Warp 4.0
             Toolkit to Speed-Pascal.
  19-Aug-97  (J”rg) Included definitions from FOURCC.H header file to avoid
             problem with FOURCC being a type and unit identifier at the
             same time.
  Aug-13-1999 Reconstucted into Runtime loading unit by P. Renaud.
  Oct-10-2000 Adjusted code to also work with Virtual Pascal
  Oct-2002 adjusted code for Free Pascal compiler.

  Versions
    1.0  - Original version.
    1.01 - Updated code for tracing.

  Compilers:
    Speed Pascal/2 versions 1.51+
    Virtual Pascal versions 2.1+
    Free Pascal versions 1.0.6+

*****************************************************************************)

Unit Dive;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    Uses
     {$IfDef SpeedPascal}
      OS2Def,
      BSEDOS;
     {$Else}
     {$IfDef VirtualPascal}
      OS2Def,
      OS2Supp,
      OS2Base;
     {$Else}
     {$IfDef FreePascal}
      OS2Def,
      OS2Supp,
      DosCalls;
     {$Else}
      Not yet implemented.
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}

    Const
      Max_DIVE_Instances = 64;

    Type
     {$IfDef VirtualPascal}
      PByte = ^Byte;
     {$EndIf}
      FourCC = ULong;
      HDIVE  = ULong;

    Const
      DIVE_Success  = $00000000;
      DIVE_Err_Invalid_Instance = $00001000;
      DIVE_Err_Source_Format = $00001001;
      DIVE_Err_Destination_Format = $00001002;
      DIVE_Err_Blitter_Not_Setup = $00001003;
      DIVE_Err_Insufficient_Length = $00001004;
      DIVE_Err_Too_Many_Instances = $00001005;
      DIVE_Err_No_Direct_Access = $00001006;
      DIVE_Err_Not_Bank_Switched = $00001007;
      DIVE_Err_Invalid_Bank_Number = $00001008;
      DIVE_Err_FB_Not_Acquired = $00001009;
      DIVE_Err_FB_Already_Acquired = $0000100a;
      DIVE_Err_Acquire_Failed = $0000100b;
      DIVE_Err_Bank_Switch_Failed = $0000100c;
      DIVE_Err_Deacquire_Failed = $0000100d;
      DIVE_Err_Invalid_Palette = $0000100e;
      DIVE_Err_Invalid_Destination_Rectl = $0000100f;
      DIVE_Err_Invalid_Buffer_Number = $00001010;
      DIVE_Err_SSMDD_Not_Installed = $00001011;
      DIVE_Err_Buffer_Already_Accessed = $00001012;
      DIVE_Err_Buffer_Not_Accessed = $00001013;
      DIVE_Err_Too_Many_Buffers = $00001014;
      DIVE_Err_Allocation_Error = $00001015;
      DIVE_Err_Invalid_LineSize = $00001016;
      DIVE_Err_Fatal_Exception = $00001017;
      DIVE_Err_Invalid_Conversion = $00001018;
      DIVE_Err_VSD_Error = $00001019;
      DIVE_Err_Color_Support = $0000101a;
      DIVE_Err_Out_Of_Range = $0000101b;
      DIVE_Warn_No_Size = $00001100;

      DIVE_Buffer_Screen = $00000000;
      DIVE_Buffer_Graphics_Plane = $00000001;
      DIVE_Buffer_Alternate_Plane = $00000002;

      DIVE_Fully_Visible = $ffffffff;

(*********************************************************************

  Notes:
    Associated/Allocated memory buffers start at:      $00000010

    Specifing DIVE_BUFFER_GRAPHICS_PLANE results in the image being
      transferred to the graphics plane.
    Specifing DIVE_BUFFER_ALTERNATE_PLANE results in the image being
      transferred to the alternate (e.g. overlay) plane.  If your
      hardware doesn't support such a plane, this is an error.
    Specifing DIVE_BUFFER_SCREEN will result in the image being
      transferred to either the graphics plane buffer or the alternate
      plane buffer based on if an alternate buffer exists and based on
      the suitability the overlay plane to accelerate the scaling of
      the image.  If DIVE chooses to use the alternate buffer, it
      will also paint the overlay "key" color on the graphics plane.
      This automatic painting does not occur if the alternate plane
      is explicitly specified.

*********************************************************************)

    Type
     {$IfDef FreePascal}
      Bool = LongBool;
      Long = LongInt;
      PULong = ^ULong;
     {$EndIf}
      DIVE_Caps = Packed record
                    ulStructLen: ULong;             { Set equal to sizeof( DIVE_Caps ) }
                    ulPlaneCount: ULong;            { Number of defined planes. }
                   { Info returned in the following fields pertains to ulPlaneID. }
                    fScreenDirect: Bool;            { TRUE if can get addressability to vram. }
                    fBankSwitched: Bool;            { TRUE if vram is bank-switched. }
                    ulDepth: ULong;                 { Number of bits per pixel. }
                    ulHorizontalResolution: ULong;  { Screen width in pixels. }
                    ulVerticalResolution: ULong;    { Screen height in pixels. }
                    ulScanLineBytes: ULong;         { Screen scan line size in bytes. }
                    fccColorEncoding: FourCC;       { Colorspace encoding of the screen. }
                    ulApertureSize: ULong;          { Size of vram aperture in bytes. }
                    ulInputFormats: ULong;          { Number of input color formats. }
                    ulOutputFormats: ULong;         { Number of output color formats. }
                    ulFormatLength: ULong;          { Length of format buffer. }
                    pFormatData: Pointer;           { Pointer to color format buffer FOURCC's. }
                  End;

      PDIVE_Caps = ^DIVE_Caps;
      Setup_Blitter = Packed record
                       { Set the ulStructLen field equal to the amount of the structure used.
                         allowable: blank lines below mark sizes of 8, 28, 32, 52, 60, or 68. }
                        ulStructLen: ULong;
                       { Set the ulInvert flags based on the following:
                          b0001 = d01 = h01 = flip the image in the horizontal direction.
                          b0010 = d02 = h02 = flip the image in the vertical direction.
                          All other bits ignored. }
                        fInvert: ULong;
                        fccSrcColorFormat: FourCC;  { This is the color format of the source data.  See "FOURCC.H" }
                        ulSrcWidth: ULong;          { This is the width of the source image in pixels. }
                        ulSrcHeight: ULong;         { This is the height of the source image in pixels. }
                       { This is the horizontal offset from which to start displaying for
                         use in displaying a sub-portion of the source image. }
                        ulSrcPosX: ULong;
                        ulSrcPosY: ULong; { This is the vertical offset from which to start displaying. }
                       { This is the dither type to use.  0 defines no dither and 1
                         defines 2x2 dither (all others ignored).  Note: dithering is only
                         supported in direct color to LUT8 conversions. }
                        ulDitherType: ULong;
                        fccDstColorFormat: FourCC;  { This is the color format of the destinaion data.  See "FOURCC.H" }
                        ulDstWidth: ULong;          { This is the width of the destination image in pixels. }
                        ulDstHeight: ULong;         { This is the height of the destination image in pixels. }
                       { This is the horizontal offset from which to start displaying for
                         use in displaying to sub-portion of the destination image. }
                        lDstPosX: Long;
                        lDstPosY: Long; { This is the vertical offset from which to start displaying. }
                       { This is the world screen horizontal position, where 0 is left.
                         These are ignored if the destination is not the screen. }
                        lScreenPosX: Long;
                        lScreenPosY: Long; { This is the world screen vertical position, where 0 is bottom. }
                       { This is the number of visible rectangular regions being passed in.
                         These are ignored if the destination is not the screen.
                         Also, if you application *KNOWS* that the region is fully visible
                         (like not going to the screen), the you can use DIVE_FULLY_VISIBLE
                         instead of making up a bogus visible region structure. }
                        ulNumDstRects: ULong;
                       { This points to an array of visible regions which defines what
                         portions of the source image are to be displayed. }
                        pVisDstRects: PRECTL; { Pointer to array of visible rectangles. }
                      End;

      PSetup_Blitter = ^Setup_Blitter;

    Const
     { Use either of the two defines as the pRGB2Entries pointer to have DIVE
       query and set the physical or default palette as source or destination.  }

      DIVE_Palette_Physical = PByte( $00000000 );
      DIVE_Palette_Default = PByte( $ffffffff );

     { Notes on palettes:
            Neither DiveSetSourcePalette nor DiveSetDestinationPalette API's will set
            the physical palette.  If your application MUST set the PHYSICAL palette,
            try using no more than 236 entries (the middle 236: 10-245, thus leaving
            the top and bottom 10 entries for the Workplace Shell).  If your
            application MUST use ALL 256 entries, it must do so as a full-screen
            (i.e. maximized) application.  Remember, No WM_REALIZEPALETTE message
            will be sent to other running applications, meaning they will not redraw
            and their colors will be all wrong.  It is not recommended that a
            developer use these commands:

         To set physical palette, do the following:
                  hps = WinGetPS( HWND_DESKTOP );
                  hdc = GpiQueryDevice( hps );
                  GpiCreateLogColorTable( hps, LCOL_PURECOLOR or LCOL_REALIZABLE,
                                          LCOLF_CONSECRGB, 0, 256, (PLONG)plRGB2Entries );
                  Gre32EntrY3( hdc, 0L, $000060C6L );
                  WinInvalidateRect( HWND_DESKTOP, (PRECTL)NULL, TRUE );
                  WinReleasePS( hps );

         To reset physical palette, do the following:
                  hps = WinGetPS( HWND_DESKTOP );
                  hdc = GpiQueryDevice( hps );
                  Gre32EntrY3( hdc, 0L, $000060C7L );
                  WinInvalidateRect( HWND_DESKTOP, (PRECTL)NULL, TRUE );
                  WinReleasePS( hps ); }

     { The following transparent blitting modes are supported: }

     { No transparency, i.e. all pixels are transferred (default) }
      DIVE_TBM_None = $00;
     { Source pixels with values that exactly match the value specified in
       ulValue1 are not transferred. }
      DIVE_TBM_Exclude_Source_Value = $01;
     { Source pixels with values that lie within the range specified in RGB
       color space specified by ulValue1 (minimum) and ulValue2 (maximum)
       are not transferred by DiveBlitImage. }
      DIVE_TBM_Exclude_Source_RGB_Range = $02;
     { Source pixels with values that lie outside the range specified in RGB
       color space specified by ulValue1 (minimum) and ulValue2 (maximum)
       are not transferred by DiveBlitImage. }
      DIVE_TBM_Include_Source_RGB_Range = $03;
     { Source pixels with values that lie within the range specified in RGB
       color space specified by ulValue1 (minimum) and ulValue2 (maximum)
       are not transferred by DiveBlitImage. }
      DIVE_TBM_Exclude_Source_YUV_Range = $04;
     { Source pixels with values that lie outside the range specified in RGB
       color space specified by ulValue1 (minimum) and ulValue2 (maximum)
       are not transferred by DiveBlitImage. }
      DIVE_TBM_Include_Source_YUV_Range = $05;

     { Notes on transparent blitting:
       Supported transparent blitting functions are all based on source pixel
       values.  A pixel in the destination image buffer is not modified if the
       corresponding pixel in the source buffer is "transparent".  The color
       values or color value ranges specified in ulValue1 and ulValue2 are
       dependent on the source image color format (fccSrcColorFormat) and the
       color space in which the range comparison is taking place.

       FOURCC_LUT8:
          The color value is specified in the low 8 bits of parameter

       FOURCC_Y888, FOURCC_Y2X2, FOURCC_Y4X4, FOURCC_YUV9, FOURCC_Y644, FOURCC_Y422:
          23:8 - Y, 15:8 - U, 7:8 - V  (bits 31:8 ignored)

       FOURCC_R565, FOURCC_R555, FOURCC_R664, FOURCC_RGB3, FOURCC_BGR3, FOURCC_RGB4,
       FOURCC_BGR4:
          23:8 - R, 15:8 - G, 7:8 - B  (bits 31:8 ignored)
          R, G, and B components are specified with 8 bit significance, regardless
          of significance in the source data.

       Transparent blitting of other source image formats is not supported.

       For range comparisons in RGB or YUV, the three components are compared
       independently against the minimum and maximum values specified by the
       ulValue1 and ulValue2 parameters respectively.  A value is considered to
       within the specified range if all three components satisfy:
       min <= value <= max.

       For EXCLUDE_SOURCE_VALUE tranparent blitting, the specified value in
       ulValue1 is assumed to be in the source color space as described above.
       For range comparisons, the values specified in ulValue1 and ulValue2 are
       assumed to be in the color space in which the range comparison is to be
       performed, either YUV or RGB.

       - For range comparisons in YUV where the source data format is a YUV
         form, the values in ulValue1 and ulValue2 are in the source YUV
         format.

       - For range comparisons in YUV where the source data format is RGB,
         conversion of source data format from RGB to YUV using standard
         CCIR601 equations is assumed (refer to fourcc.h).

       - For range comparisons in RGB where the source data format is an RGB
         form, the values in ulValue1 and ulValue2 specify the RGB range with
         5 bits significance in R, 6 bits in G, and 5 bits in B.

       - For range comparisons in RGB where the source data format is YUV,
         conversion of source data format from YUV to RGB using standard
         CCIR601 equations is assumed (refer to fourcc.h). }

      FourCC_Scrn  = 0;

      FourCC_R565  = Ord('R')
                   + Ord('5') shl 8
                   + Ord('6') shl 16
                   + Ord('5') shl 24; { mmioFOURCC( 'R', '5', '6', '5' ) }

      FourCC_R555  = Ord('R')
                   + Ord('5') shl 8
                   + Ord('5') shl 16
                   + Ord('5') shl 24; { mmioFOURCC( 'R', '5', '5', '5' ) }

      FourCC_R664  = Ord('R')
                   + Ord('6') shl 8
                   + Ord('6') shl 16
                   + Ord('4') shl 24; { mmioFOURCC( 'R', '6', '6', '4' ) }

      FourCC_RGB3  = Ord('R')
                   + Ord('G') shl 8
                   + Ord('B') shl 16
                   + Ord('3') shl 24; { mmioFOURCC( 'R', 'G', 'B', '3' ) }

      FourCC_BGR3  = Ord('B')
                   + Ord('G') shl 8
                   + Ord('R') shl 16
                   + Ord('3') shl 24; { mmioFOURCC( 'B', 'G', 'R', '3' ) }

      FourCC_RGB4  = Ord('R')
                   + Ord('G') shl 8
                   + Ord('B') shl 16
                   + Ord('4') shl 24; { mmioFOURCC( 'R', 'G', 'B', '4' ) }

      FourCC_BGR4  = Ord('B')
                   + Ord('G') shl 8
                   + Ord('R') shl 16
                   + Ord('4') shl 24; { mmioFOURCC( 'B', 'G', 'R', '4' ) }

      FourCC_LUT8  = Ord('L')
                   + Ord('U') shl 8
                   + Ord('T') shl 16
                   + Ord('8') shl 24; { mmioFOURCC( 'L', 'U', 'T', '8' ) }

      FourCC_LT12  = Ord('L')
                   + Ord('T') shl 8
                   + Ord('1') shl 16
                   + Ord('2') shl 24; { mmioFOURCC( 'L', 'T', '1', '2' ) }

      FourCC_GREY  = Ord('G')
                   + Ord('R') shl 8
                   + Ord('E') shl 16
                   + Ord('Y') shl 24; { mmioFOURCC( 'G', 'R', 'E', 'Y' ) }

      FourCC_GY16  = Ord('G')
                   + Ord('Y') shl 8
                   + Ord('1') shl 16
                   + Ord('6') shl 24; { mmioFOURCC( 'G', 'Y', '1', '6' ) }

      FourCC_Y888  = Ord('Y')
                   + Ord('8') shl 8
                   + Ord('8') shl 16
                   + Ord('8') shl 24; { mmioFOURCC( 'Y', '8', '8', '8' ) }

      FourCC_Y2X2  = Ord('Y')
                   + Ord('2') shl 8
                   + Ord('X') shl 16
                   + Ord('2') shl 24; { mmioFOURCC( 'Y', '2', 'X', '2' ) }

      FourCC_Y4X4  = Ord('Y')
                   + Ord('4') shl 8
                   + Ord('X') shl 16
                   + Ord('4') shl 24; { mmioFOURCC( 'Y', '4', 'X', '4' ) }

      FourCC_YUV9  = Ord('Y')
                   + Ord('U') shl 8
                   + Ord('V') shl 16
                   + Ord('9') shl 24; { mmioFOURCC( 'Y', 'U', 'V', '9' ) }

      FourCC_Y644  = Ord('Y')
                   + Ord('6') shl 8
                   + Ord('4') shl 16
                   + Ord('4') shl 24; { mmioFOURCC( 'Y', '6', '4', '4' ) }

      FourCC_MONO  = Ord('M')
                   + Ord('O') shl 8
                   + Ord('N') shl 16
                   + Ord('O') shl 24; { mmioFOURCC( 'M', 'O', 'N', 'O' ) }

      FourCC_Y422  = Ord('Y')
                   + Ord('4') shl 8
                   + Ord('2') shl 16
                   + Ord('2') shl 24; { mmioFOURCC( 'Y', '4', '2', '2' ) }

      FourCC_Y42B  = Ord('Y')
                   + Ord('4') shl 8
                   + Ord('2') shl 16
                   + Ord('B') shl 24; { mmioFOURCC( 'Y', '4', '2', 'B' ) }

      FourCC_Y42D  = Ord('Y')
                   + Ord('4') shl 8
                   + Ord('2') shl 16
                   + Ord('D') shl 24; { mmioFOURCC( 'Y', '4', '2', 'D' ) }

      FourCC_Y411  = Ord('Y')
                   + Ord('4') shl 8
                   + Ord('1') shl 16
                   + Ord('1') shl 24; { mmioFOURCC( 'Y', '4', '1', '1' ) }

      FourCC_VGA   = Ord('V')
                   + Ord('G') shl 8
                   + Ord('A') shl 16
                   + Ord(' ') shl 24; { mmioFOURCC( 'V', 'G', 'A', ' ' ) }

(*****************************************************************************

     DIVE color format definitions:

       FOURCC_SCRN : Use the fourcc of the screen, typically LUT8, R565, or
                     BGR3.

       FOURCC_R565 : This is single plane two Byte per pixel format:
                     in USHORT: "rrrr rggg  gggb bbbb"
                                "4321 0543  2104 3210"
                     in memory: "gggb bbbb  rrrr rggg"
                                "2104 3210  4321 0543"

       FOURCC_R555 : This is single plane two Byte per pixel format:
                     in USHORT: "xrrr rrgg  gggb bbbb"
                                "-432 1043  2104 3210"
                     in memory: "gggb bbbb  xrrr rrgg"
                                "2104 3210  -432 1043"

       FOURCC_R664 : This is single plane two Byte per pixel format:
                     in USHORT: "rrrr rrgg  gggg bbbb"
                                "5432 1054  3210 3210"
                     in memory: "gggg bbbb  rrrr rrgg"
                                "3210 3210  5432 1054"

       FOURCC_RGB3 : This is single plane three Byte per pixel format:
                     in ULong:  "xxxx xxxx  bbbb bbbb  gggg gggg  rrrr rrrr"
                                "---- ----  7654 3210  7654 3210  7654 3210"
                     in memory: "rrrr rrrr  gggg gggg  bbbb bbbb"
                                "7654 3210  7654 3210  7654 3210"

       FOURCC_BGR3 : This is single plane three Byte per pixel format:
                     in ULong:  "xxxx xxxx  rrrr rrrr  gggg gggg  bbbb bbbb"
                                "---- ----  7654 3210  7654 3210  7654 3210"
                     in memory: "bbbb bbbb  gggg gggg  rrrr rrrr"
                                "7654 3210  7654 3210  7654 3210"

       FOURCC_RGB4 : This is single plane four Byte per pixel format:
                     in ULong:  "0000 0000  bbbb bbbb  gggg gggg  rrrr rrrr"
                                "---- ----  7654 3210  7654 3210  7654 3210"
                     in memory: "rrrr rrrr  gggg gggg  bbbb bbbb  0000 0000"
                                "7654 3210  7654 3210  7654 3210  ---- ----"

       FOURCC_BGR4 : This is single plane four Byte per pixel format:
                     in ULong:  "0000 0000  rrrr rrrr  gggg gggg  bbbb bbbb"
                                "---- ----  7654 3210  7654 3210  7654 3210"
                     in memory: "bbbb bbbb  gggg gggg  rrrr rrrr  0000 0000"
                                "7654 3210  7654 3210  7654 3210  ---- ----"

       FOURCC_LUT8 : This is a single plane one Byte per pixel format:
                     in Byte:   "7654 3210"
                     in memory: "7654 3210"
                     An 256 entry BGR4 palette represents the lookup table.

       FOURCC_LT12 : This is a single plane two Byte per pixel format:
                     in USHORT: "0000 ba98  7654 3210"
                     in memory: "7654 3210  0000 ba98"
                     An 4096 entry BGR4 palette represents the lookup table.

       FOURCC_Y888 : This is a three plane one Byte per component pixel format:
                     ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
                     ³              ³     In Y888, each of the three consecutive
                     ³      Y       ³     planes are of the same size (i.e. the
                     ³   [0..255]   ³     chrominance planes are not subsampled).
                     ³  7654  3210  ³
                     ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ     Normal CCIR601 conversions apply:
                     ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿     R = Y + ( Cr - 128 ) * 1.370
                     ³      Cr      ³     G = Y - ( Cb - 128 ) * 0.336
                     ³   [0..255]   ³           - ( Cr - 128 ) * 0.698
                     ³ center = 128 ³     B = Y + ( Cb - 128 ) * 1.730
                     ³  7654  3210  ³
                     ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ     Y = R * 0.299 + G * 0.587 + B * 0.114
                     ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿         U = ( B - Y ) * 0.492
                     ³      Cb      ³         V = ( R - Y ) * 0.877
                     ³   [0..255]   ³     Cb = U + 128
                     ³ center = 128 ³     Cr = V + 128
                     ³  7654  3210  ³
                     ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

       FOURCC_Y2X2 : This is a three plane one Byte per component pixel format:
                     ÚÄÄÄÄ¿
                     ³    ³   Same as Y888, except that the Cr and Cb planes
                     ³    ³   are subsampled 2x2.
                     ÀÄÄÄÄÙ
                     ÚÄÄ¿
                     ³  ³
                     ÀÄÄÙ
                     ÚÄÄ¿
                     ³  ³
                     ÀÄÄÙ

       FOURCC_Y4X4 : This is a three plane one Byte per component pixel format:
                     ÚÄÄÄÄ¿
                     ³    ³   Same as Y888, except that the Cr and Cb planes
                     ³    ³   are subsampled 4x4.
                     ÀÄÄÄÄÙ
                     Ú¿
                     ÀÙ
                     Ú¿
                     ÀÙ

       FOURCC_YUV9 : This is a three plane one Byte per component pixel format:
                     Same as Y4X4.

       FOURCC_Y644 : This is a two plane one Byte per component pixel format:
                     ÚÄÄÄÄ¿
                     ³    ³   The first plane is a Y plane: "00YY YYYY" "--54 3210"
                     ³    ³   The second plane a UV combined plane, and it
                     ÀÄÄÄÄÙ      is 4x4 subsampled: "UUUU VVVV" "3210 3210"
                     Ú¿          To convert from the four-bit chrominance
                     ÀÙ          components to normal 8-bit, do:
                                     U = 6.375 * ( U' - 5 )
                                     V = 7.500 * ( V' - 6 )

       FOURCC_MONO : This is a single plane one bit per pixel format:
                     ÚÄÄÄÄ¿
                     ³    ³   Each Byte is "0123 4567" in pixel order left to
                     ³    ³   right where a zero bit corresponds to black and
                     ÀÄÄÄÄÙ   a one bit corresponds to white.

       FOURCC_Y422 : This is a single plane three component interleaved format:
                     ÚÄÄÄÄ¿
                     ³    ³   "yyyy yyyy" "uuuu uuuu" "yyyy yyyy" "vvvv vvvv"
                     ³    ³   "7654 3210" "7654 3210" "7654 3210" "7654 3210"
                     ÀÄÄÄÄÙ   where each of the above repeating groups represent
                              two pixels.  The left Y, the U and the V combine to
                              form the left CCIR601 color, and the right Y, the
                              U and the V combine to form the right.  This is
                              effectively a 2x1 subsampling.

       FOURCC_Y42B : Same as FOURCC_Y422, except Byte swapped within words:
                     ÚÄÄÄÄ¿
                     ³    ³   "uuuu uuuu" "yyyy yyyy" "vvvv vvvv" "yyyy yyyy"
                     ³    ³   "7654 3210" "7654 3210" "7654 3210" "7654 3210"
                     ÀÄÄÄÄÙ

       FOURCC_Y42D : Same as FOURCC_Y422, except Byte swapped within DWORDs:
                     ÚÄÄÄÄ¿
                     ³    ³   "vvvv vvvv" "yyyy yyyy" "uuuu uuuu" "yyyy yyyy"
                     ³    ³   "7654 3210" "7654 3210" "7654 3210" "7654 3210"
                     ÀÄÄÄÄÙ

       FOURCC_Y411 : This is a single plane three component interleaved format:
                     ÚÄÄÄÄ¿
                     ³    ³   Use four consecutive 2-Byte words as four pixels.
                     ³    ³   The is effectively a 4x1 subsampling.  Each word
                     ÀÄÄÄÄÙ   has it's own 7-bit luminance and a chrominance part:

                  Cb6:Cb5:Cr6:Cr5:???:???:???:???  Ya6:Ya5:Ya4:Ya3:Ya2:Ya1:Ya0:???
                  Cb4:Cb3:Cr4:Cr3:???:???:???:???  Yb6:Yb5:Yb4:Yb3:Yb2:Yb1:Yb0:???
                  Cb2:Cb1:Cr2:Cr1:???:???:???:???  Yc6:Yc5:Yc4:Yc3:Yc2:Yc1:Yc0:???
                  Cb0:???:Cr0:???:???:???:???:???  Yd6:Yd5:Yd4:Yd3:Yd2:Yd1:Yd0:???
                                                  ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
                  Therefore, four pixels in a     ³        Cr         ³
                  row share a chrominace pair     ÃÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´
                  and look like:                  ³        Cb         ³
                                                  ÃÄÄÄÄÂÄÄÄÄÂÄÄÄÄÂÄÄÄÄ´
                                                  ³ Ya ³ Yb ³ Yc ³ Yd ³
                                                  ÀÄÄÄÄÁÄÄÄÄÁÄÄÄÄÁÄÄÄÄÙ

       FOURCC_VGA  : This is a single plane 16 color format:
                     ÚÄÄÄÄ¿
                     ³    ³   Each Byte is "xxxx yyyy" "3210 3210" where 'x'
                     ³    ³   is the first pixel and 'y' is the next.  The 16
                     ÀÄÄÄÄÙ   colors are the standard VGA colors.




     DIVE conversion support matrix:

             R  R  R  R  B  R  B  L  L  G  G  Y  Y  Y  Y  Y  M  Y  Y  V
             5  5  6  G  G  G  G  U  T  R  Y  8  2  4  U  6  O  4  4  G
             6  5  6  B  R  B  R  T  1  E  1  8  X  X  V  4  N  2  1  A
    out |in  5  5  4  3  3  4  4  8  2  Y  6  8  2  4  9  4  O  2  1
    ----|--------------------------------------------------------------
    R565|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    R555|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    R664|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    RGB3|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    BGR3|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    RGB4|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    BGR4|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    LUT8|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    LT12|                            X
    GREY|                               X
    GY16|                                  X
    Y888|
    Y2X2|
    Y4X4|
    YUV9|
    Y644|
    MONO|
    Y422|    X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X  X
    Y411|
    VGA |

******************************************************************************)

    Var
     {$IfDef SpeedPascal}
      DIVEQueryCaps: Function( pDiveCaps: PDIVE_Caps; ulPlaneBufNum: ULong ): ULong; APIEntry;

      DIVEOpen: Function( Var phDiveInst: HDIVE; fNonScreenInstance: Bool; ppFrameBuffer: Pointer ): ULong; APIEntry;

      DIVEClose: Function( hDiveInst: HDIVE ): ULong; APIEntry;

      DiveSetupBlitter: Function( hDiveInst: HDIVE; pSetupBlitter: PSetup_Blitter ): ULong; APIEntry;

      DiveBlitImage: Function( hDiveInst: HDIVE; ulSrcBufNumber, ulDstBufNumber: ULong ): ULong; APIEntry;

      DiveAcquireFrameBuffer: Function( hDiveInst: HDIVE; prectlDst: PRECTL ): ULong; APIEntry;

      DiveSwitchBank: Function( hDiveInst: HDIVE; ulBankNumber: ULong ): ULong; APIEntry;

      DiveDeacquireFrameBuffer: Function( hDiveInst: HDIVE ): ULong; APIEntry;

      DiveCalcFrameBufferAddress: Function( hDiveInst: HDIVE; prectlDest: PRECTL; Var ppDestinationAddress: Byte; pulBankNumber, pulRemLinesInBank: PULong ): ULong; APIEntry;

     { Notes on DiveAllocImageBuffer:
         If pbImageBuffer is not NULL, the buffer is associated rather than
         allocated.  If pbImageBuffer is not NULL and the buffer number
         pointed to by pulBufferNumber is non-zero, a new buffer pointer is
         associated with the buffer number.  Even though no memory is
         allocated by DiveAllocImageBuffer when user-allocated buffers are
         associated, DiveFreeImageBuffer should be called to release the
         buffer association to avoid using up available buffer indexes.
         The specified line size will be used if a buffer is allocated in
         system memory, or if a user buffer is associated.  If the
         specified line size is zero, the allocated line size is rounded up
         to the nearest DWORD boundry. }

      DiveAllocImageBuffer: Function( hDiveInst: HDIVE; pulBufferNumber: PULONG; fccColorSpace: FourCC; ulWidth, ulHeight, ulLineSizeBytes: ULong; pbImageBuffer: PBYTE ): ULong; APIEntry;

      DiveFreeImageBuffer: Function( hDiveInst: HDIVE; ulBufferNumber: ULong ): ULong; APIEntry;

      DiveBeginImageBufferAccess: Function( hDiveInst: HDIVE; ulBufferNumber: ULong; Var ppbImageBuffer: PByte; pulBufferScanLineBytes, pulBufferScanLines: PULong ): ULong; APIEntry;

      DiveEndImageBufferAccess: Function( hDiveInst: HDIVE; ulBufferNumber: ULong ): ULong; APIEntry;

      DiveSetDestinationPalette: Function( hDiveInst: HDIVE; ulStartIndex, ulNumEntries: ULong; pbRGB2Entries: PByte ): ULong; APIEntry;

      DiveSetSourcePalette: Function( hDiveInst: HDIVE; ulStartIndex, ulNumEntries: ULong; pbRGB2Entries: PBYTE ): ULong; APIEntry;

      DIVESetTransparentBlitMode: Function( hDIVEInst: HDIVE; ulTransBlitMode, ulValue1, ulValue2: ULong ): ULong; APIEntry;
     {$Else}
     {$IfDef VirtualPascal}
     {$Cdecl+}
      DIVEQueryCaps: Function( pDiveCaps: PDIVE_Caps; ulPlaneBufNum: ULong ): ULong;

      DIVEOpen: Function( Var phDiveInst: HDIVE; fNonScreenInstance: Bool; ppFrameBuffer: Pointer ): ULong;

      DIVEClose: Function( hDiveInst: HDIVE ): ULong;

      DiveSetupBlitter: Function( hDiveInst: HDIVE; pSetupBlitter: PSetup_Blitter ): ULong;

      DiveBlitImage: Function( hDiveInst: HDIVE; ulSrcBufNumber, ulDstBufNumber: ULong ): ULong;

      DiveAcquireFrameBuffer: Function( hDiveInst: HDIVE; prectlDst: PRECTL ): ULong;

      DiveSwitchBank: Function( hDiveInst: HDIVE; ulBankNumber: ULong ): ULong;

      DiveDeacquireFrameBuffer: Function( hDiveInst: HDIVE ): ULong;

      DiveCalcFrameBufferAddress: Function( hDiveInst: HDIVE; prectlDest: PRECTL; Var ppDestinationAddress: Byte; pulBankNumber, pulRemLinesInBank: PULong ): ULong;

      DiveAllocImageBuffer: Function( hDiveInst: HDIVE; pulBufferNumber: PULONG; fccColorSpace: FourCC; ulWidth, ulHeight, ulLineSizeBytes: ULong; pbImageBuffer: PBYTE ): ULong;

      DiveFreeImageBuffer: Function( hDiveInst: HDIVE; ulBufferNumber: ULong ): ULong;

      DiveBeginImageBufferAccess: Function( hDiveInst: HDIVE; ulBufferNumber: ULong; Var ppbImageBuffer: Pointer; pulBufferScanLineBytes, pulBufferScanLines: PULong ): ULong;

      DiveEndImageBufferAccess: Function( hDiveInst: HDIVE; ulBufferNumber: ULong ): ULong;

      DiveSetDestinationPalette: Function( hDiveInst: HDIVE; ulStartIndex, ulNumEntries: ULong; pbRGB2Entries: PByte ): ULong;

      DiveSetSourcePalette: Function( hDiveInst: HDIVE; ulStartIndex, ulNumEntries: ULong; pbRGB2Entries: PBYTE ): ULong;

      DIVESetTransparentBlitMode: Function( hDIVEInst: HDIVE; ulTransBlitMode, ulValue1, ulValue2: ULong ): ULong;
     {$Cdecl-}
     {$Else}
     {$IfDef FreePascal}
      DIVEQueryCaps: Function( pDiveCaps: PDIVE_Caps; ulPlaneBufNum: ULong ): ULong; Cdecl;

      DIVEOpen: Function( Var phDiveInst: HDIVE; fNonScreenInstance: Bool; ppFrameBuffer: Pointer ): ULong; Cdecl;

      DIVEClose: Function( hDiveInst: HDIVE ): ULong; Cdecl;

      DiveSetupBlitter: Function( hDiveInst: HDIVE; pSetupBlitter: PSetup_Blitter ): ULong; Cdecl;

      DiveBlitImage: Function( hDiveInst: HDIVE; ulSrcBufNumber, ulDstBufNumber: ULong ): ULong; Cdecl;

      DiveAcquireFrameBuffer: Function( hDiveInst: HDIVE; prectlDst: PRECTL ): ULong; Cdecl;

      DiveSwitchBank: Function( hDiveInst: HDIVE; ulBankNumber: ULong ): ULong; Cdecl;

      DiveDeacquireFrameBuffer: Function( hDiveInst: HDIVE ): ULong; Cdecl;

      DiveCalcFrameBufferAddress: Function( hDiveInst: HDIVE; prectlDest: PRECTL; Var ppDestinationAddress: Byte; pulBankNumber, pulRemLinesInBank: PULong ): ULong; Cdecl;

      DiveAllocImageBuffer: Function( hDiveInst: HDIVE; pulBufferNumber: PULONG; fccColorSpace: FourCC; ulWidth, ulHeight, ulLineSizeBytes: ULong; pbImageBuffer: PBYTE ): ULong; Cdecl;

      DiveFreeImageBuffer: Function( hDiveInst: HDIVE; ulBufferNumber: ULong ): ULong; Cdecl;

      DiveBeginImageBufferAccess: Function( hDiveInst: HDIVE; ulBufferNumber: ULong; Var ppbImageBuffer: Pointer; pulBufferScanLineBytes, pulBufferScanLines: PULong ): ULong; Cdecl;

      DiveEndImageBufferAccess: Function( hDiveInst: HDIVE; ulBufferNumber: ULong ): ULong; Cdecl;

      DiveSetDestinationPalette: Function( hDiveInst: HDIVE; ulStartIndex, ulNumEntries: ULong; pbRGB2Entries: PByte ): ULong; Cdecl;

      DiveSetSourcePalette: Function( hDiveInst: HDIVE; ulStartIndex, ulNumEntries: ULong; pbRGB2Entries: PBYTE ): ULong; Cdecl;

      DIVESetTransparentBlitMode: Function( hDIVEInst: HDIVE; ulTransBlitMode, ulValue1, ulValue2: ULong ): ULong; Cdecl;
     {$Else}
      Not yet defined.
     {$EndIf} {FP}
     {$EndIf} {VP}
     {$EndIf} {SP}

{----------------------------------------------------------------------------}

  Implementation

   { This switch Generates additional tracing code }
    {$UnDef Trace}
    {$Define noTrace}

    Uses
     {$IfDef Trace}
      Trace,
     {$EndIf}
      ECodes;

   {$IfDef SpeedPascal}
    Type
      PChar = CString;
   {$EndIf} {SP}

    Const
     {$IfDef VirtualPascal} {$X+} {$EndIf}
      DIVEOpen_Name: PChar = 'DiveOpen';
      DIVEClose_Name: PChar = 'DiveClose';
      DIVEQueryCaps_Name: PChar = 'DiveQueryCaps';
      DIVEBlitImage_Name: PChar = 'DiveBlitImage';
      DIVESwitchBank_Name: PChar = 'DiveSwitchBank';
      DIVESetupBlitter_Name: PChar = 'DiveSetupBlitter';
      DIVEFreeImageBuffer_Name: PChar = 'DiveFreeImageBuffer';
      DIVEAllocImageBuffer_Name: PChar = 'DiveAllocImageBuffer';
      DIVESetSourcePalette_Name: PChar = 'DiveSetSourcePalette';
      DIVEAcquireFrameBuffer_Name: PChar = 'DiveAcquireFrameBuffer';
      DIVEDeacquireFrameBuffer_Name: PChar = 'DiveDeacquireFrameBuffer';
      DIVEEndImageBufferAccess_Name: PChar = 'DiveEndImageBufferAccess';
      DIVESetDestinationPalette_Name: PChar = 'DiveSetDestinationPalette';
      DIVECalcFrameBufferAddress_Name: PChar = 'DiveCalcFrameBufferAddress';
      DIVEBeginImageBufferAccess_Name: PChar = 'DiveBeginImageBufferAccess';
      DIVESetTransparentBlitMode_Name: PChar = 'DiveSetTransparentBlitMode';

    Var
     { This holds the dive handle }
      DIVEHandle: LongInt;

     { This holds the old exit procedure }
      Old_Exit_Procedure: Pointer;

     {$IfDef Trace}
     { This holds the trace file if needed }
      Trace_File: Trace_File_Type;
     {$EndIf}

{----------------------------------------------------------------------------}

(***************************************

  Function:  Dummy function.

    This function does nothing but
    return an error code.

***************************************)

    Function Dummy_Function: ULong;
     {$IfDef Speed} APIEntry; {$Else} Cdecl; {$EndIf} Far;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dummy_Function starting' );
       {$EndIf}
        Dummy_Function := 999;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Dummy_Function finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Dive exit procedure.

    This procedure closes the dive
    system properly.

***************************************)

    Procedure DIVE_Exit_Procedure; Far;
      Begin
       { Restore old exit routine }
        ExitProc := Old_Exit_Procedure;
       {$IfDef PTrace}
        WriteOut( 'DIVE.DIVE_Exit_Procedure starting' );
       {$EndIf}
       {$IfDef Trace}
        TWriteLn( Trace_File, 'DIVE_Exit_Procedure starting' );
       {$EndIf}
        If ( ApplicationType = 1 ) and ( DIVEHandle <> 0 )
          then
            Begin
             { Free the DIVE system }
              DosFreeModule( DIVEHandle );
              DIVEHandle := 0;
            End;
       {$IfDef Trace}
        TDone( Trace_File, 'DIVE_Exit_Procedure finished' );
       {$EndIf}
       {$IfDef PTrace}
        WriteOut( 'DIVE.DIVE_Exit_Procedure finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Procedure:  Initialize.

    This procedure sets up the DIVE
      system depending on the
      application type.

***************************************)

    Procedure Initialize;
      Var
        FResult: Pointer;
       {$IfDef SpeedPascal}
        DIVEObjectNameBuffer: CString;
       {$Else}
       {$IfDef VirtualPascal}
        DIVEObjectNameBuffer: packed array [ 0 .. 255 ] of Char;
       {$Else}
       {$IfDef FreePascal}
        DIVEObjectNameBuffer: ShortString;
       {$Else}
        DIVEObjectNameBuffer: String;
       {$EndIf} {FP}
       {$EndIf} {VP}
       {$EndIf} {SP}
        Result: LongInt;
      Begin
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize starting' );
       {$EndIf}
        DIVEHandle := 0;
        If ApplicationType = 1
          then
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize: Application type is 1 - GUI application' );
             {$EndIf}
              DosLoadModule( DIVEObjectNameBuffer, SizeOf( DIVEObjectNameBuffer ), 'DIVE', DIVEHandle );
              If DIVEHandle <> 0
                then
                  Begin
                   { Set up new exit procedure }
                    Old_Exit_Procedure := ExitProc;
                    ExitProc := @DIVE_Exit_Procedure;
                   {$IfNDef FreePascal}
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEQueryCaps_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEQueryCaps := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEOpen_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEOpen := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEClose_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEClose := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetupBlitter_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVESetupBlitter := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEBlitImage_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEBlitImage := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEAcquireFrameBuffer_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEAcquireFrameBuffer := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESwitchBank_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVESwitchBank := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEDeacquireFrameBuffer_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEDeacquireFrameBuffer := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVECalcFrameBufferAddress_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVECalcFrameBufferAddress := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEAllocImageBuffer_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEAllocImageBuffer := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEFreeImageBuffer_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEFreeImageBuffer := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEBeginImageBufferAccess_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEBeginImageBufferAccess := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEEndImageBufferAccess_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVEEndImageBufferAccess := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetDestinationPalette_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVESetDestinationPalette := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetSourcePalette_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVESetSourcePalette := FResult;
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetTransparentBlitMode_Name, FResult );
                    If Result <> 0
                      then
                        RunError( Result )
                      else
                        DIVESetTransparentBlitMode := FResult;
                   {$Else}
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEQueryCaps_Name, Pointer( DIVEQueryCaps ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEOpen_Name, Pointer( DIVEOpen ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEClose_Name, Pointer( DIVEClose ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetupBlitter_Name, Pointer( DIVESetupBlitter ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEBlitImage_Name, Pointer( DIVEBlitImage ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEAcquireFrameBuffer_Name, Pointer( DIVEAcquireFrameBuffer ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESwitchBank_Name, Pointer( DIVESwitchBank ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEDeacquireFrameBuffer_Name, Pointer( DIVEDeacquireFrameBuffer ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVECalcFrameBufferAddress_Name, Pointer( DIVECalcFrameBufferAddress ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEAllocImageBuffer_Name, Pointer( DIVEAllocImageBuffer ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEFreeImageBuffer_Name, Pointer( DIVEFreeImageBuffer ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEBeginImageBufferAccess_Name, Pointer( DIVEBeginImageBufferAccess ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVEEndImageBufferAccess_Name, Pointer( DIVEEndImageBufferAccess ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetDestinationPalette_Name, Pointer( DIVESetDestinationPalette ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetSourcePalette_Name, Pointer( DIVESetSourcePalette ) );
                    If Result <> 0
                      then
                        RunError( Result );
                    Result := DOSQueryProcAddr( DIVEHandle, 0, DIVESetTransparentBlitMode_Name, Pointer( DIVESetTransparentBlitMode ) );
                    If Result <> 0
                      then
                        RunError( Result );
                   {$EndIf} {FP}
                  End;
            End
          else
            Begin
             {$IfDef Trace}
              TWriteLn( Trace_File, 'Initialize: Application type is 0 - Console / FullScreen application' );
             {$EndIf}
              FResult := @Dummy_Function;

             {$IfNDef FreePascal}
              DIVEQueryCaps := FResult;
              DIVEOpen := FResult;
              DIVEClose := FResult;
              DIVESetupBlitter := FResult;
              DIVEBlitImage := FResult;
              DIVEAcquireFrameBuffer := FResult;
              DIVESwitchBank := FResult;
              DIVEDeacquireFrameBuffer := FResult;
              DIVECalcFrameBufferAddress := FResult;
              DIVEAllocImageBuffer := FResult;
              DIVEFreeImageBuffer := FResult;
              DIVEBeginImageBufferAccess := FResult;
              DIVEEndImageBufferAccess := FResult;
              DIVESetDestinationPalette := FResult;
              DIVESetSourcePalette := FResult;
              DIVESetTransparentBlitMode := FResult;
             {$Else}
              Pointer( DIVEQueryCaps ) := FResult;
              Pointer( DIVEOpen ) := FResult;
              Pointer( DIVEClose ) := FResult;
              Pointer( DIVESetupBlitter ) := FResult;
              Pointer( DIVEBlitImage ) := FResult;
              Pointer( DIVEAcquireFrameBuffer ) := FResult;
              Pointer( DIVESwitchBank ) := FResult;
              Pointer( DIVEDeacquireFrameBuffer ) := FResult;
              Pointer( DIVECalcFrameBufferAddress ) := FResult;
              Pointer( DIVEAllocImageBuffer ) := FResult;
              Pointer( DIVEFreeImageBuffer ) := FResult;
              Pointer( DIVEBeginImageBufferAccess ) := FResult;
              Pointer( DIVEEndImageBufferAccess ) := FResult;
              Pointer( DIVESetDestinationPalette ) := FResult;
              Pointer( DIVESetSourcePalette ) := FResult;
              Pointer( DIVESetTransparentBlitMode ) := FResult;
             {$EndIf} {FP}

            End;
       {$IfDef Trace}
        TWriteLn( Trace_File, 'Initialize finished' );
       {$EndIf}
      End;

{----------------------------------------------------------------------------}

(***************************************

  Unit main.

    Set up the trace file if needed.
    Initialize unit variables.

***************************************)

  Begin
   {$IfDef PTrace}
    WriteOut( 'DIVE starting' );
   {$EndIf}
   {$IfDef Trace}
    TSetup( Trace_File, 'Dive.Txt', 'Unit starting' );
   {$EndIf}
    Initialize;
   {$IfDef Trace}
    TWriteLn( Trace_File, 'Unit started' );
   {$EndIf}
   {$IfDef PTrace}
    WriteOut( 'DIVE started' );
   {$EndIf}
  End.


