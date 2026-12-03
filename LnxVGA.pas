(*****************************************************************************

  Linux VGA
    Unit version 0.1 - Beta

  This unit provides an application programming Interface to the LINUX
  operating system's VGA code for Pascal programs.

  Purpose:
    To provide an interface to the LINUX operating system.

  How it works:

  Features:

  Limitations:

  Warnings:

  Versions:
    0.1 - Original version translated from the various LINUX headers.

  Copyrights:
    None.

  Authors:
    Translated from C to Pascal by Paul Renaud.

  Compilers:
    Free Pascal versions 1.0.4+

  Systems
    Linux Intel(32).

  VGAlib version 1.2 - (c) 1993 Tommy Frandsen

  This library is free software; you can redistribute it and/or modify it
  without any restrictions.  This library is distributed in the hope that it
  will be useful, but without any warranty.
  Extended for svgalib by Harm Hanemaayer and Hartmut Schirmer

*****************************************************************************)

Unit LnxVGA;

  Interface

    Uses
      LinuxAPI;

    {include <sys/types.h> }
    {include <sys/time.h> }

    {$ifdef __cplusplus }
    extern "C"
    {$endif}

    Const
      GTEXT = 0; {Compatible with VGAlib v1.2}
      G320x200x16 = 1;
      G640x200x16 = 2;
      G640x350x16 = 3;
      G640x480x16 = 4;
      G320x200x256 = 5;
      G320x240x256 = 6;
      G320x400x256 = 7;
      G360x480x256 = 8;
      G640x480x2 = 9;
      G640x480x256 = 10;
      G800x600x256 = 11;
      G1024x768x256 = 12;
      G1280x1024x256 = 13; {Additional modes.}
      G320x200x32K = 14;
      G320x200x64K = 15;
      G320x200x16M = 16;
      G640x480x32K = 17;
      G640x480x64K = 18;
      G640x480x16M = 19;
      G800x600x32K = 20;
      G800x600x64K = 21;
      G800x600x16M = 22;
      G1024x768x32K = 23;
      G1024x768x64K = 24;
      G1024x768x16M = 25;
      G1280x1024x32K = 26;
      G1280x1024x64K = 27;
      G1280x1024x16M = 28;
      G800x600x16 = 29;
      G1024x768x16 = 30;
      G1280x1024x16 = 31;
      G720x348x2 = 32; {Hercules emulation mode}
      G320x200x16M32 = 33; {32-bit per pixel modes.}
      G640x480x16M32 = 34;
      G800x600x16M32 = 35;
      G1024x768x16M32 = 36;
      G1280x1024x16M32 = 37;
     {additional resolutions}
      G1152x864x16 = 38;
      G1152x864x256 = 39;
      G1152x864x32K = 40;
      G1152x864x64K = 41;
      G1152x864x16M = 42;
      G1152x864x16M32 = 43;
      G1600x1200x16 = 44;
      G1600x1200x256 = 45;
      G1600x1200x32K = 46;
      G1600x1200x64K = 47;
      G1600x1200x16M = 48;
      G1600x1200x16M32 = 49;
      G320x240x256V = 50;
      G320x240x32K = 51;
      G320x240x64K = 52;
      G320x240x16M = 53;
      G320x240x16M32 = 54;
      G400x300x256 = 55;
      G400x300x32K = 56;
      G400x300x64K = 57;
      G400x300x16M = 58;
      G400x300x16M32 = 59;
      G512x384x256 = 60;
      G512x384x32K = 61;
      G512x384x64K = 62;
      G512x384x16M = 63;
      G512x384x16M32 = 64;
      G960x720x256 = 65;
      G960x720x32K = 66;
      G960x720x64K = 67;
      G960x720x16M = 68;
      G960x720x16M32 = 69;
      G1920x1440x256 = 70;
      G1920x1440x32K = 71;
      G1920x1440x64K = 72;
      G1920x1440x16M = 73;
      G1920x1440x16M32 = 74;
     {The following modes have been introduced by SciTech Display Doctor}
      G320x400x256V  = 75;
      G320x400x32K = 76;
      G320x400x64K = 77;
      G320x400x16M = 78;
      G320x400x16M32 = 79;
      G640x400x256 = 80;
      G640x400x32K = 81;
      G640x400x64K = 82;
      G640x400x16M = 83;
      G640x400x16M32 = 84;
      G320x480x256 = 85;
      G320x480x32K = 86;
      G320x480x64K = 87;
      G320x480x16M = 88;
      G320x480x16M32 = 89;
      G720x540x256 = 90;
      G720x540x32K = 91;
      G720x540x64K = 92;
      G720x540x16M = 93;
      G720x540x16M32 = 94;
      G848x480x256 = 95;
      G848x480x32K = 96;
      G848x480x64K = 97;
      G848x480x16M = 98;
      G848x480x16M32 = 99;
      G1072x600x256 = 100;
      G1072x600x32K = 101;
      G1072x600x64K = 102;
      G1072x600x16M = 103;
      G1072x600x16M32 = 104;
      G1280x720x256 = 105;
      G1280x720x32K = 106;
      G1280x720x64K = 107;
      G1280x720x16M = 108;
      G1280x720x16M32 = 109;
      G1360x768x256 = 110;
      G1360x768x32K = 111;
      G1360x768x64K = 112;
      G1360x768x16M = 113;
      G1360x768x16M32 = 114;
      G1800x1012x256 = 115;
      G1800x1012x32K = 116;
      G1800x1012x64K = 117;
      G1800x1012x16M = 118;
      G1800x1012x16M32 = 119;
      G1920x1080x256 = 120;
      G1920x1080x32K = 121;
      G1920x1080x64K = 122;
      G1920x1080x16M = 123;
      G1920x1080x16M32 = 124;
      G2048x1152x256 = 125;
      G2048x1152x32K = 126;
      G2048x1152x64K = 127;
      G2048x1152x16M = 128;
      G2048x1152x16M32 = 129;
      G2048x1536x256 = 130;
      G2048x1536x32K = 131;
      G2048x1536x64K = 132;
      G2048x1536x16M = 133;
      G2048x1536x16M32 = 134;
      G512x480x256 = 135;
      G512x480x32K = 136;
      G512x480x64K = 137;
      G512x480x16M = 138;
      G512x480x16M32 = 139;
      G400x600x256 = 140;
      G400x600x32K = 141;
      G400x600x64K = 142;
      G400x600x16M = 143;
      G400x600x16M32 = 144;
      __GLastMode = G400x600x16M32;

    Var
      GLastMode: LongInt;

    Function VGA_SetMode( Mode: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_setmode';

    Function VGA_HasMode( Mode: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_hasmode';

    Function VGA_SetFlipChar( C: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_setflipchar';

    Function VGA_Clear: LongInt;
      Cdecl; external 'vga' name 'vga_clear';

    Function VGA_Flip: LongInt;
      Cdecl; external 'vga' name 'vga_flip';

    Function VGA_GetXDim: LongInt;
      Cdecl; external 'vga' name 'vga_getxdim';

    Function VGA_GetYDim: LongInt;
      Cdecl; external 'vga' name 'vga_getydim';

    Function VGA_GetColors: LongInt;
      Cdecl; external 'vga' name 'vga_getcolors';

    Function VGA_SetPalette( Index, Red, Green, Blue: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_setpalette';

    Function VGA_GetPalette( Index: LongInt; Var Red, Green, Blue: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_getpalette';

    Function VGA_SetPalVec( Start, Num: LongInt; Var Pal: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_setpalvec';

    Function VGA_GetPalVec( Start, Num: LongInt; Var Pal: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_getpalvec';

    Function VGA_ScreenOff: LongInt;
      Cdecl; external 'vga' name 'vga_screenoff';

    Function VGA_ScreenOn: LongInt;
      Cdecl; external 'vga' name 'vga_screenon';

    Function VGA_SetColor( Color: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_setcolor';

    Function VGA_DrawPixel( X, Y: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_drawpixel';

    Function VGA_DrawLine( X1, Y1, X2, Y2: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_drawline';

    Function VGA_DrawScanLine( Line: LongInt; Var Colors ): LongInt;
      Cdecl; external 'vga' name 'vga_drawscanline';

    Function VGA_DrawScanSegment( Var Colors; X, Y, Length: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_drawscansegment';

    Function VGA_GetPixel( X, Y: LongInt ): LongInt; {Added.}
      Cdecl; external 'vga' name 'vga_getpixel';

    Function VGA_GetScanSegment( Var Colors; X, Y, Length: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_getscansegment';

    Function VGA_GetCh: LongInt;
      Cdecl; external 'vga' name 'vga_getch';

    Function VGA_DumpRegs: LongInt;
      Cdecl; external 'vga' name 'vga_dumpregs';

   { Extensions to VGAlib v1.2 }

    Const
     {blit flags}
      Have_BitBlit = 1;
      Have_FillBlit = 2;
      Have_ImageBlit = 4;
      Have_HLineListBlit = 8;
      Have_BlitWait = 16;
     {other flags}
      Have_RWPage = 1; {vga_setreadpage() / vga_setwritepage() available}
      Is_Interlaced = 2; {mode is interlaced}
      Is_ModeX = 4; {ModeX style 256 colors}
      Is_DynamicMode = 8; {Dynamic defined mode}
      Capable_Linear = 16; {Can go to linear addressing mode.}
      Is_Linear = 32; {Linear addressing enabled.}
      Ext_Info_Available = 64; {Returned modeinfo contains valid extended fields}
      RGB_Misordered = 128; {Mach32 32bpp uses 0BGR instead of BGR0.}
     {As of this version 1.25 also used to signal if real RGB (red first in memory) is used instead of BGR (Mach32 DAC 4)}
      Have_Ext_Set = 256; {vga_ext_set() available}

    Type
      VGA_ModeInfo = Record
                       Width,
                       Height,
                       BytesPerPixel,
                       Colors,
                       LineWidth, {Scanline width in bytes}
                       MaxLogicalWidth, {Maximum logical scanline width}
                       StartAddressRange, {Changeable bits set}
                       MaxPixels, {Video memory/bytes per pixel}
                       HaveBlit, {Mask of blit functions available}
                       Flags, {other flags}
                      {extended fields}
                       ChipType, {ChipType detected}
                       Memory, {VideoMemory in KB}
                       LineWidth_Unit: LongInt; {use only a multiple of this as parameter for Set_LogicalWith and Set_DisplayStart}
                       Linear_Aperture: Pointer; {Points to mmap secondary mem aperture of card (nil if unavailable)}
                       Aperture_Size: LongInt; {Size of aperture in KB if size>=VideoMemory. 0 if unavailable}
                       Set_Aperture_Page: Procedure( Page: LongInt ); {If aperture_Size<VideoMemory select a memory page}
                       Extensions: Pointer; {Points to copy of eeprom for mach32}
                     End;
      VGA_ModeInfo_Pointer = ^VGA_ModeInfo;

    Function VGA_GetModeInfo( Mode: LongInt ): VGA_ModeInfo_Pointer;
      Cdecl; external 'vga' name 'vga_getmodeinfo';

    Function VGA_GetDefaultMode: LongInt;
      Cdecl; external 'vga' name 'vga_getdefaultmode';

    Function VGA_GetCurrentMode: LongInt;
      Cdecl; external 'vga' name 'vga_getcurrentmode';

    Function VGA_GetCurrentChipSet: LongInt;
      Cdecl; external 'vga' name 'vga_getcurrentchipset';

    Function VGA_GetModeName( Mode: LongInt ): PChar;
      Cdecl; external 'vga' name 'vga_getmodename';

    Function VGA_GetModeNumber( Name: PChar ): LongInt;
      Cdecl; external 'vga' name 'vga_getmodenumber';

    Function VGA_LastModeNumber: LongInt;
      Cdecl; external 'vga' name 'vga_lastmodenumber';

    Function VGA_GetOptMode( X, Y, Colors, BytesPerPixel, C: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_getoptmode';

    Var
      Graph_Mem: Pointer; external 'vga' name 'graph_mem';

    Function VGA_GetGraphMem: Pointer;
      Cdecl; external 'vga' name 'vga_getgraphmem';

    Procedure VGA_SetPage( P: LongInt );
      Cdecl; external 'vga' name 'vga_setpage';

    Procedure VGA_SetReadPage( P: LongInt );
      Cdecl; external 'vga' name 'vga_setreadpage';

    Procedure VGA_SetWritePage( P: LongInt );
      Cdecl; external 'vga' name 'vga_setwritepage';

    Procedure VGA_SetLogicalWidth( W: LongInt );
      Cdecl; external 'vga' name 'vga_setlogicalwidth';

    Procedure VGA_SetDisplayStart( A: LongInt );
      Cdecl; external 'vga' name 'vga_setdisplaystart';

    Procedure VGA_WaitRetrace;
      Cdecl; external 'vga' name 'vga_waitretrace';

    Function VGA_ClaimVideoMemory( N: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_claimvideomemory';

    Procedure VGA_DisableDriverReport;
      Cdecl; external 'vga' name 'vga_disabledriverreport';

    Function VGA_SetModeX: LongInt;
      Cdecl; external 'vga' name 'vga_setmodeX';

    Function VGA_Init: LongInt;
      Cdecl; external 'vga' name 'vga_init'; { Used to return void in svgalib <= 1.12.}

    Function VGA_GetMouseType: LongInt;
      Cdecl; external 'vga' name 'vga_getmousetype';

    Function VGA_GetMonitorType: LongInt;
      Cdecl; external 'vga' name 'vga_getmonitortype';

    Procedure VGA_SetMouseSupport( S: LongInt );
      Cdecl; external 'vga' name 'vga_setmousesupport';

    Procedure VGA_LockVC;
      Cdecl; external 'vga' name 'vga_lockvc';

    Procedure VGA_UnlockVC;
      Cdecl; external 'vga' name 'vga_unlockvc';

    Function VGA_GetKey: LongInt;
      Cdecl; external 'vga' name 'vga_getkey';

    Function VGA_OkToWrite: LongInt;
      Cdecl; external 'vga' name 'vga_oktowrite';

    Procedure VGA_CopyToPlanar256( VirtualP: PChar; Pitch, VOffset, VPitch, W, H: LongInt );
      Cdecl; external 'vga' name 'vga_copytoplanar256';

    Procedure VGA_CopyToPlanar16( VirtualP: PChar; Pitch, VOffset, VPitch, W, H: LongInt );
      Cdecl; external 'vga' name 'vga_copytoplanar16';

    Procedure VGA_CopyToPlane( VirtualP: PChar; Pitch, VOffset, VPitch, W, H, Plane: LongInt );
      Cdecl; external 'vga' name 'vga_copytoplane';

    Function VGA_SetLinearAddressing: LongInt;
      Cdecl; external 'vga' name 'vga_setlinearaddressing';

    Type
      ShutDown_Routine_Type = Procedure; Cdecl;

    Procedure VGA_Safety_Fork( ShutDown_Routine: ShutDown_Routine_Type );
      Cdecl; external 'vga' name 'vga_safety_fork';

    Const
      Undefined = 0;
      VGA = 1;
      ET4000 = 2;
      CIRRUS = 3;
      TVGA8900 = 4;
      OAK = 5;
      EGA = 6;
      S3 = 7;
      ET3000 = 8;
      MACH32 = 9;
      GVGA6400 = 10;
      ARK = 11;
      ATI = 12;
      ALI = 13;
      MACH64 = 14;
      CHIPS = 15;
      APM = 16;
      NV3 = 17;
      ET6000 = 18;
      VESA = 19;
      MX = 20;
      PARADISE = 21;
      RAGE = 22;
      BANSHEE = 23;
     { Hor. sync }
      MON640_60 = 0; {31.5 KHz (standard VGA)}
      MON800_56 = 1; {35.1 KHz (old SVGA)}
      MON1024_43I = 2; {35.5 KHz (low-end SVGA, 8514)}
      MON800_60 = 3; {37.9 KHz (SVGA)}
      MON1024_60 = 4; {48.3 KHz (SVGA non-interlaced)}
      MON1024_70 = 5; {56.0 KHz (SVGA high frequency)}
      MON1024_72 = 6;

    Procedure VGA_SetChipSet( C: LongInt );
      Cdecl; external 'vga' name 'vga_setchipset';

    Procedure VGA_SetChipSetAndFeatures( C, Par1, Par2: LongInt );
      Cdecl; external 'vga' name 'vga_setchipsetandfeatures';

    Procedure VGA_GetTextFont( Var Font );
      Cdecl; external 'vga' name 'vga_gettextfont';

    Procedure VGA_PutTextFont( Var Font );
      Cdecl; external 'vga' name 'vga_puttextfont';

    Procedure VGA_SetTextModeRegs( Var Regs );
      Cdecl; external 'vga' name 'vga_settextmoderegs';

    Procedure VGA_GetTextModeRegs( Var Regs );
      Cdecl; external 'vga' name 'vga_gettextmoderegs';

    Function VGA_White: LongInt;
      Cdecl; external 'vga' name 'vga_white';

    Function VGA_SetEGAColor( C: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_setegacolor';

    Function VGA_SetRGBColor( R, G, B: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_setrgbcolor';

    Procedure VGA_BitBlt( SrcAddr, DestAddr, W, H, Pitch: LongInt );
      Cdecl; external 'vga' name 'vga_bitblt';

    Procedure VGA_ImageBlt( SrcAddr: Pointer; DestAddr, W, H, Pitch: LongInt );
      Cdecl; external 'vga' name 'vga_imageblt';

    Procedure VGA_FillBlt( DestAddr, W, H, Pitch, C: LongInt );
      Cdecl; external 'vga' name 'vga_fillblt';

    Procedure VGA_HLineListBlt( YMin, N: LongInt; Var XMin, XMax: LongInt; Pitch, C: LongInt );
      Cdecl; external 'vga' name 'vga_hlinelistblt';

    Procedure VGA_BlitWait;
      Cdecl; external 'vga' name 'vga_blitwait';

    Function VGA_Ext_Set_( What: LongInt ): LongInt;  {unfinished}
      Cdecl; external 'vga' name 'vga_ext_set';

    Function VGA_Accel( Operation: LongInt ): LongInt; {unfinished}
      Cdecl; external 'vga' name 'vga_accel';

    Function VGA_AddTiming( PixelClock, HDisplay, HSyncStart, HSyncEnd, HTotal, VDisplay, VSyncStart, VSyncEnd, VTotal, Flags: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_addtiming';

    Function VGA_ChangeTiming( PixelClock, HDisplay, HSyncStart, HSyncEnd, HTotal, VDisplay, VSyncStart, VSyncEnd, VTotal, Flags: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_changetiming';

    Function VGA_GetCurrentTiming( Var PixelClock, HDisplay, HSyncStart, HSyncEnd, HTotal, VDisplay, VSyncStart, VSyncEnd, VTotal, Flags: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_getcurrenttiming';

    Function VGA_AddMode( XDim, YDim, Cols, XBytes, BytesPP: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_addmode';

    Function VGA_GuessTiming( X, Y, Clue, Arg: LongInt ): LongInt;
      Cdecl; external 'vga' name 'vga_guesstiming';

    Const
     {Valid values for what in vga_ext_set:}
      VGA_Ext_Available = 0; {supported flags}
      VGA_Ext_Set = 1; {set flag(s)}
      VGA_Ext_Clear = 2; {clear flag(s)}
      VGA_Ext_Reset = 3; {set/clear flag(s)}
      VGA_Ext_Page_Offset = 4; {set an offset for all subsequent vga_set*page() calls Like: vga_ext_set(VGA_EXT_PAGE_OFFSET, 42); returns the previous offset value.}
      VGA_Ext_Font_Size = 5; {the (maximal) size of the font buffer}
     {Valid params for VGA_EXT_AVAILABLE:}
      VGA_Avail_Set = 0; {vga_ext_set sub funcs}
      VGA_Avail_Accel = 1; {vga_accel sub funcs}
      VGA_Avail_Flags = 2; {known flags for VGA_EXT_SET}
      VGA_Avail_ROP = 3; {vga_accel ROP sub funcs}
      VGA_Avail_Transparency = 4; {vga_accel TRANSPARENCY sub funcs}
      VGA_Avail_ROPModes = 5; {vga_accel ROP modes supported funcs}
      VGA_Avail_TransModes = 6; {vga_accel TRANSPARENCY modes supported}
     {Known flags to vga_ext_set()}
      VGA_CLUT8 = 1; {8 bit DAC entries}
     {Acceleration interface}
     {Accel operations}
      Accel_FillBox = 1; {Simple solid fill}
      Accel_ScreenCopy = 2; {Simple screen-to-screen BLT}
      Accel_PutImage = 3; {Straight image transfer}
      Accel_DrawLine = 4; {General line draw}
      Accel_SetFGColor = 5; {Set foreground color}
      Accel_SetBGColor = 6; {Set background color}
      Accel_SetTransparency = 7; {Set transparency mode}
      Accel_SetRasterOp = 8; {Set raster-operation}
      Accel_PutBitmap = 9; {Color-expand bitmap}
      Accel_ScreenCopyBitmap = 10; {Color-expand from screen}
      Accel_DrawHLineList = 11; {Draw horizontal spans}
      Accel_SetMode = 12; {Set blit strategy}
      Accel_Sync = 13; {Wait for blits to finish}
      Accel_SetOffset = 14; {Set screen offset}
      Accel_ScreenCopyMono = 15; {Monochrome screen-to-screen BLT}
      Accel_PolyLine = 16; {Draw multiple lines}
      Accel_PolyHLine = 17; {Draw multiple horizontal spans}
      Accel_PolyFillMode = 18; {Set polygon mode}
     {Corresponding bitmask}
      AccelFlag_FillBox  = $1; {Simple solid fill}
      AccelFlag_ScreenCopy = $2; {Simple screen-to-screen BLT}
      AccelFlag_PutImage = $4; {Straight image transfer}
      AccelFlag_DrawLine = $8; {General line draw}
      AccelFlag_SetFGColor = $10; {Set foreground color}
      AccelFlag_SetBGColor = $20; {Set background color}
      AccelFlag_SetTransparency = $40; {Set transparency mode}
      AccelFlag_SetRasterOp = $80; {Set raster-operation}
      AccelFlag_PutBitmap = $100; {Color-expand bitmap}
      AccelFlag_ScreenCopyBitmap = $200; {Color-exand from screen}
      AccelFlag_DrawHLineList = $400; {Draw horizontal spans}
      AccelFlag_SetMode = $800; {Set blit strategy}
      AccelFlag_Sync = $1000; {Wait for blits to finish}
      AccelFlag_SetOffset = $2000; {Set screen offset}
      AccelFlag_ScreenCopyMono = $4000; {Monochrome screen-to-screen BLT}
      AccelFlag_PolyLine = $8000; {Draw multiple lines}
      AccelFlag_PolyHLine = $10000; {Draw multiple horizontal spans}
      AccelFlag_PolyFillMode = $20000; {Set polygon mode}
     {Mode for SetTransparency}
      Disable_Transparency_Color = 0;
      Enable_Transparency_Color = 1;
      Disable_Bitmap_Transparency = 2;
      Enable_Bitmap_Transparency = 3;
     {Flags for SetMode (accelerator interface)}
      Blits_Sync = 0;
      Blits_In_Background = $1;
     {Raster ops}
      ROP_Copy = 0; {Straight copy}
      ROP_Or = 1; {Source OR destination}
      ROP_And = 2; {Source AND destination}
      ROP_XOr = 3; {Source XOR destination}
      ROP_Invert = 4; {Invert destination}
     {For the poly funcs}
      Accel_Start = 1;
      Accel_End = 2;

    Type
     {These definitions are taken from other include files }
      Select_Type = LongInt;
      Fd_Set = Select_Type;

   { wait for keypress, mousemove, I/O, timeout. cf. select (3) for details on all parameters execept which. NULL is a valid argument for any of the ptrs. }
    Function VGA_WaitEvent( Which: LongInt; Var In_, Out_, Except_: Fd_Set; Var TimeOut: TimeVal ): LongInt;
      Cdecl; external 'vga' name 'vga_waitevent';

   { valid values for what ( | is valid to combine them }
    Const
      VGA_MouseEvent = 1;
      VGA_KeyEvent = 2;

   { return value >= has bits set for mouse/keyboard events detected.  mouse and raw keyboard events are already
     handled and their bits removed from *in when vga_waitevent returns. VGA_KEYEVENT relates to vga_getch NOT vga_getkey.
     return values < 0 signal errors. In this case check errno. }

   {Background running}
    Procedure VGA_RunInBackground( stat: LongInt ); {unfinished}
      Cdecl; external 'vga' name 'vga_runinbackground';

    Const
      VGA_GotoBack = -1;
      VGA_ComeFromBack = -2;

    Function VGA_RunInBackground_Version: LongInt;
      Cdecl; external 'vga' name 'vga_runinbackground_version';

{new}

    Const
      Mouse_LeftButton = 4;
      Mouse_MiddleButton = 2;
      Mouse_RightButton = 1;
      Mouse_FourthButton = 8;
      Mouse_FifthButton = 16;
      Mouse_SixthButton = 32;
      Mouse_ResetButton = 64;

    Function Mouse_Update: LongInt;
      Cdecl; external 'vga' name 'mouse_update';

    Function Mouse_GetX: LongInt;
      Cdecl; external 'vga' name 'mouse_getx';

    Function Mouse_GetY: LongInt;
      Cdecl; external 'vga' name 'mouse_gety';

    Function Mouse_GetButton: LongInt;
      Cdecl; external 'vga' name 'mouse_getbutton';

{new}

{----------------------------------------------------------------------------}

  Implementation

{----------------------------------------------------------------------------}

  Begin
    GLastMode := VGA_LastModeNumber;
  End.


