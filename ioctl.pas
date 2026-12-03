(*****************************************************************************

   ioctl command encoding: 32 bits total, command in lower 16 bits,
    size of the parameter structure in the lower 14 bits of the
    upper 16 bits.
    Encoding the size of the parameter structure in the ioctl request
    is useful for catching programs compiled with old versions
    and to avoid overwriting user space outside the user buffer area.
    The highest 2 bits are reserved for indicating the ``access mode''.
    NOTE: This limits the max parameter size to 16kB -1 !

    The following is for compatibility across the various Linux
    platforms.  The generic ioctl numbering scheme doesn't really enforce
    a type field.  De facto, however, the top 8 bits of the lower 16
    bits are indeed used as a type field, so we might just as well make
    this explicit here.  Please be sure to use the decoding macros
    below from now on.

  Compilers
    Virtual Pascal versions 2.1+
    Free Pascal versions 3+

*****************************************************************************)

Unit ioctl;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

   {$IfDef FreePascal}
    {$PackRecords C}
   {$EndIf}

    Const
      _IOC_NRBITS = 8;
      _IOC_TYPEBITS = 8;

    (*
     * Let any architecture override either of the following before
     * including this file.
     *)

     {$ifndef _IOC_SIZEBITS}
      _IOC_SIZEBITS = 14;
     {$endif}
     {$ifndef _IOC_DIRBITS}
      _IOC_DIRBITS = 2;
     {$endif}

      _IOC_NRMASK = (1 shl _IOC_NRBITS)-1;
      _IOC_TYPEMASK = (1 shl _IOC_TYPEBITS)-1;
      _IOC_SIZEMASK = (1 shl _IOC_SIZEBITS)-1;
      _IOC_DIRMASK = (1 shl _IOC_DIRBITS)-1;
      _IOC_NRSHIFT = 0;
      _IOC_TYPESHIFT = _IOC_NRSHIFT+_IOC_NRBITS;
      _IOC_SIZESHIFT = _IOC_TYPESHIFT+_IOC_TYPEBITS;
      _IOC_DIRSHIFT = _IOC_SIZESHIFT+_IOC_SIZEBITS;

    (*
     * Direction bits, which any architecture can choose to override
     * before including this file.
     *)

     {$ifndef _IOC_NONE}
      _IOC_NONE = 0;
     {$endif}
     {$ifndef _IOC_WRITE}
      _IOC_WRITE = 1;
     {$endif}
     {$ifndef _IOC_READ}
      _IOC_READ = 2;
     {$endif}

    function _IOC( dir, _type, nr, size: longint ): longint;

    function _IO( _type: Char; nr: longint ): longint;

    function _IOR( _type: Char; nr, size: longint ): longint;

    function _IOW( _type: Char; nr, size: longint ): longint;

    function _IOWR( _type, nr, size: longint ): longint;

    function _IOR_BAD( _type, nr, size: longint ): longint;

    function _IOW_BAD( _type, nr, size: longint ): longint;

    function _IOWR_BAD( _type, nr, size: longint ): longint;

    function _IOC_DIR( nr: longint ): longint;

    function _IOC_TYPE( nr: longint ): longint;

    function _IOC_NR( nr: longint ): longint;

    function _IOC_SIZE( nr: longint ): longint;


    const
     { ...and for the drivers/sound files...  }
      IOC_IN = _IOC_WRITE shl _IOC_DIRSHIFT;
      IOC_OUT = _IOC_READ shl _IOC_DIRSHIFT;
      IOC_INOUT = (_IOC_WRITE or _IOC_READ) shl _IOC_DIRSHIFT;
      IOCSIZE_MASK = _IOC_SIZEMASK shl _IOC_SIZESHIFT;
      IOCSIZE_SHIFT = _IOC_SIZESHIFT;

{----------------------------------------------------------------------------}

  Implementation

{----------------------------------------------------------------------------}

    function _IOC( dir, _type, nr, size: longint ): longint;
      begin
       _IOC := (((dir shl _IOC_DIRSHIFT) or (_type shl _IOC_TYPESHIFT)) or (nr shl _IOC_NRSHIFT)) or (size shl _IOC_SIZESHIFT);
      end;

    function _IO( _type: Char; nr: longint ): longint;
      begin
        _IO := _IOC( _IOC_NONE, Ord( _type ), nr, 0 );
     end;

    function _IOR( _type: Char; nr, size: longint ): longint;
      begin
        _IOR := _IOC( _IOC_READ, Ord( _type ), nr, size );
      end;

    function _IOW( _type: Char; nr, size: longint ): longint;
      begin
        _IOW := _IOC( _IOC_WRITE, Ord( _type ), nr, size );
      end;

    function _IOWR( _type, nr, size: longint ): longint;
      begin
        _IOWR := _IOC( _IOC_READ or _IOC_WRITE, _type, nr, size );
      end;

    function _IOR_BAD( _type, nr, size: longint ): longint;
      begin
        _IOR_BAD := _IOC( _IOC_READ, _type, nr, size );
      end;

    function _IOW_BAD( _type, nr, size: longint ): longint;
      begin
        _IOW_BAD := _IOC( _IOC_WRITE, _type, nr, size );
      end;

    function _IOWR_BAD( _type, nr, size: longint ): longint;
      begin
        _IOWR_BAD := _IOC( _IOC_READ or _IOC_WRITE, _type, nr, size );
      end;

    function _IOC_DIR( nr: longint ): longint;
      begin
        _IOC_DIR := ( nr shr _IOC_DIRSHIFT ) and _IOC_DIRMASK;
      end;

    function _IOC_TYPE( nr: longint ): longint;
      begin
        _IOC_TYPE := ( nr shr _IOC_TYPESHIFT ) and _IOC_TYPEMASK;
      end;

    function _IOC_NR( nr: longint ): longint;
      begin
        _IOC_NR := ( nr shr _IOC_NRSHIFT ) and _IOC_NRMASK;
      end;

    function _IOC_SIZE( nr :longint ): longint;
      begin
        _IOC_SIZE := ( nr shr _IOC_SIZESHIFT ) and _IOC_SIZEMASK;
      end;

{----------------------------------------------------------------------------}

  end.


