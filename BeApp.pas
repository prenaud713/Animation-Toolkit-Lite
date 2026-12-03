(*****************************************************************************

  Be Application
    Unit version 1.1 {unfinished}

  This unit provides an interface to the Be Operating system.
    Free Pascal's version appears to be incomplete.

  How it works.
    Defines the external routines for the linker to use.

  Features:
    A port of the many of the application files from BeOS

  Limitations:
    Not every routine has been tested properly.

  Notes:
    This translation was done manually as I ran into too many problems
      when I tried to write a translation program.
    I can't guarantee that the code was translated properly as I have very
      limited knowledge of C++
    Some of the problems that I encountered are like these...
      'void *itemname'
      can be translated into
        Var Itemname;
        or
        ItemName: Pointer;
    or take this example...
      'const char *itemname'
      can be translated into
        const Itemname: PChar;
        or
        ItemName PChar;
    And the list is endless.

  Warnings:
    Not completely tested.
    Integer size not yet determined, assuming 16 bits.

  Versions:
    1.0 - Original version - translated from the BeOS headers.
    1.1 - Updated code for newer compiler versions.

  Copyright (portion) 1993-2000, all rights reserved
    BeOS Inc. { Note that Be Inc no longer exists. RIP }

  Compilers:
    Free Pascal versions 2+

  Systems:
    BeOS.

*****************************************************************************)

Unit BeApp;

 { Determine which compiler is building }
  {$I Compiler}

  Interface

    {$IfDef FreePascal}
     {$Mode ObjFPC}  { Must be declared for the use of classes }
    {$EndIf}

   {$IfNDef FreePascal}  { For debugging purposes only }
   {$IfNDef BeOS}
    This unit is not for this platform.
   {$EndIf} {BeOS}
   {$EndIf} {FP}

   { Note: I haven't tested the other platforms yet }
   {$Define Intel}   { This instructs the compiler to use the Intel code }
   {$UnDef PowerPC}  { This instructs the compiler to use the PowerPC code }

    Uses
      BeInt,
      BeKernel;

    Const
      LinkLib = 'be.so';

{----------------}
{ My definitions }
{----------------}

    Type
     { Integer = LongInt } {temp}
      Float = Single;
      Bool = LongBool;
      Long = LongInt;
      UChar = Byte;

{------------}
{ Predefines }
{------------}

    Type
     { predefine the classes for compiler }
      BAppFileInfo = Class; {resolved}
      BBitMap = Class; {resolved}
      BBlockCache = Class; {resolved}
      BButton = Class; {resolved}
      BClipboard = Class; {resolved}
      BCursor = Class; {resolved}
      BDirectory = Class; {resolved}
      BEntry = Class; {resolved}
      BFile = Class; {resolved}
      BInputDevice = Class; {resolved}
      BInvoker = Class; {resolved}
      BLocker = Class; {resolved}
      BLooper = Class; {resolved}
      BMenu = Class; {resolved}
      BMenuBar = Class; {resolved}
      BMenuField = Class; {resolved}
      BMenuItem = Class; {resolved}
      BMenuWindow = Class;
      BMessage = Class; {resolved}
      BMessageFilter = Class; {resolved}
      BMessageQueue = Class; {resolved}
      BMessageRunner = Class; {resolved}
      BMessenger = Class; {resolved}
      BNodeInfo = Class; {resolved}
      BOutlineListView = Class; {resolved}
      BPath = Class; {resolved}
      BPicture = Class; {resolved}
      BPopUpMenu = Class; {resolved}
      BPrivateScreen = Class;
{      BRegion = Class; } {resolved}
      BResources = Class; {resolved}
      BScrollBar = Class; {resolved}
      BScrollView = Class; {resolved}
      BShape = Class; {resolved}
      BShelf = Class;  {resolved}
      BString = Class; {resolved}
      BSymLink = Class;
      BTextControl = Class; {resolved}
      BTextView = Class; {resolved}
      BView = Class; {resolved}
      BVolume = Class; {resolved}
      Entry_Ref = Class; {struct} {resolved}
      Node_Ref = Class; {struct} {resolved}
      _BInlineInput_ = Class;
      _BLineBuffer_ = Class;
      _BSession_ = Class;
      _BStyleBuffer_ = Class;
      _BTextChangeResult_ = Class;
      _BTextGapBuffer_ = Class;
      _BTextInput_ = Class;
      _BTextTrackState_ = Class;
      _BUndoBuffer_ = Class;
      _BWidthBuffer_ = Class;
      _ObserverList = Class;
      _ExtraMenuData_ = Class;
      _TContainerViewFilter_ = Class;

{-------------------------------------------}
{ Archivable.h - copyright 1993-98, Be Inc. }
{-------------------------------------------}

    Type
      PBArchivable = ^BArchivable;
      BArchivable = Class
                     public
                      Constructor BArchivable;
                      Destructor finishBArchivable; virtual;
                      Constructor BArchivable( Var From: BMessage );
                      Function Archive( Var Into: BMessage; Deep: Bool ): Status_T; virtual; {const}
                      Function Instantiate( Var From: BMessage ): PBArchivable; {static}
                     { private or reserved }
                      Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                     private
                      Procedure _ReservedArchivable1; virtual;
                      Procedure _ReservedArchivable2; virtual;
                      Procedure _ReservedArchivable3; Virtual;
                     private
                      _Reserved_BArchivable: packed array [ 1 .. 2 ] of LongWord;
                    End;
      Instantiation_Func = Function( Var Data: BMessage ): PBArchivable;

    Function Instantiate_Object( Var From: BMessage; Var Id: Image_Id ): PBArchivable;
      CDecl; external LinkLib name 'instantiate_object';

    Function Instantiate_Object( Var From: BMessage ): PBArchivable;
      Cdecl; external LinkLib name 'instantiate_object';

    Function Validate_Instantiation( Var From: BMessage; Name: PString ): Bool;
      Cdecl; external LinkLib name 'validate_instantiation';

    Function Find_Instantiation_Func( Name, Sig: PString ): Instantiation_Func;
      Cdecl; external LinkLib name 'find_instantiation_func';

    Function Find_Instantiation_Func( Class_Name: PString ): Instantiation_Func;
      Cdecl; external LinkLib name 'find_instantiation_func';

    Function Find_Instantiation_Func( Var Archive_Data: BMessage ): Instantiation_Func;
      Cdecl; external LinkLib name 'find_instantiation_func';

{-------------------------------------}
{ List.h - copyright 1993-98, Be Inc. }
{-------------------------------------}

    { Warning: Not thread safe }

    Type
      CompFunction = Function: Int32;
      DoForFunction = Function( Var Data ): Bool;
      PBList = ^BList;
      BList = Class
               public
                Constructor BList( ItemsPerBlock: {=20} Int32 );
                Constructor BList( const Data: BList );
                Destructor finishBList; virtual;
               { BList &operator=(const BList &from) }
               { adding & removing items }
                Function AddItem( Var Item ): Bool;
                Function AddItem( Var Item; AtIndex: Int32 ): Bool;
                Function AddList( Var NewItems: BList ): Bool;
                Function AddList( Var NewItems: BList; AtIndex: Int32 ): Bool;
                Function RemoveItem( Var Item ): Bool;
                Function RemoveItem( Index: Int32 ): Pointer;
                Function RemoveItems( Index, Count: Int32 ): Bool;
                Function ReplaceItem( Index: Int32; Var NewItem ): Bool;
                Procedure MakeEmpty;
               { Reordering items }
                Procedure SortItems( Cmp: CompFunction; Var Stuff1, Stuff2: Pointer ); { void SortItems(int (*cmp)(const void *, const void *)) }
                Function SwapItems( IndexA, IndexB: Int32 ): Bool;
                Function MoveItem( FromIndex, ToIndex: Int32 ): Bool;
               { Retrieving items }
                Function ItemAt( Index: Int32 ): Pointer; {const}
                Function ItemAtFast( Index: Int32 ): Pointer; {const}
                Function FirstItem: Pointer; {const}
                Function LastItem: Pointer; {const}
                Function Items: Pointer; {const}
               { querying the list }
                Function HasItem( Var Item ): Bool; {const}
                Function IndexOf( Var Item ): Int32; {const}
                Function CountItems: Int32; {const}
                Function IsEmpty: Bool; {const}
               { Iterating over the list }
                Procedure DoForEach( Data: DoForFunction );
                Procedure DoForEach( Data: DoForFunction; Var Data2 );
               { private or reserved }
               private
                Procedure _ReservedList1; virtual;
                Procedure _ReservedList2; virtual;
                Procedure Resize( Count: Int32 );
               private
                fObjectList: Pointer;
                fPhysicalSize: Size_T;
                fItemCount,
                fBlockSize: Int32;
                _Reserved_BList: packed array [ 1 .. 2 ] of LongWord;
              End;

{----------------------------------------}
{ Handler.h - copyright 1995-98, Be Inc. }
{----------------------------------------}

    Const
      B_Observe_What_Change = 'be:observe_change_what';
      B_Observe_Original_What = 'be:observe_orig_what';
      B_Observe_Observe_All: LongWord = $FFFFFFFF;

    Type
      PBLooper = ^BLooper;
      PBHandler = ^BHandler;
      BHandler = Class( BArchivable )
                  public
                   Constructor BHandler( Name: PString );
                   Destructor finishBHandler; virtual;
                  { archiving }
                   Constructor BHandler( Var Data: BMessage );
                   Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                   Function Archive( Var Data: BMessage; Deep: Bool ): Status_T; virtual; {const}
                  { Bhandler guts }
                   Procedure MessageReceived( Var Message: BMessage ); virtual;
                   Function Looper: PBLooper; {const}
                   Procedure SetName( Name: PString );
                   Function Name: PString; {const}
                   Procedure SetNextHandler( Var Handler: BHandler ); virtual;
                   Function NextHandler: PBHandler; {const}
                  { Message filtering }
                   Procedure AddFilter( Var Filter: BMessageFilter ); virtual;
                   Function RemoveFilter( Var Filter: BMessageFilter ): Bool; virtual;
                   Procedure SetFilterList( Var Filters: BList ); virtual;
                   Function FilterList: PBList;
                   Function LookLooper: Bool;
                   Function LockLooperWithTimeout( TimeOut: BigTime_T ): Status_T;
                   Procedure UnlockLooper;
                  { Scripting  }
                   Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; MProperty: PString ): PBHandler; virtual;
                   Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                  { observer calls, inter-looper and inter-team }
                   Function StartWatching( Data: BMessenger; What: LongWord ): Status_T;
                   Function StartWatchingAll( Data: BMessenger ): Status_T;
                   Function StopWatching( Data: BMessenger; What: LongWord ): Status_T;
                   Function StopWatchingAll( Data: BMessenger ): Status_T;
                  { Observer calls for observing targets in the same Blooper }
                   Function StartWatching( Var Data: BHandler; What: LongWord ): Status_T;
                   Function StartWatchingAll( Var Data: BHandler ): Status_T;
                   Function StopWatching( Var Data: BHandler; What: LongWord ): Status_T;
                   Function StopWatchingAll( Var Data: BHandler ): Status_T;
                  { reserved }
                   Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                  { notifier calls }
                   Procedure SendNotices( What: LongWord; Var Data: BMessage ); virtual;
                   Function IsWatched: Bool; {const}
                  private
                   { _Inherited: BArchivable }
                   { friend inline int32 _get_object_token_(const BHandler *) }
                   { friend class BLooper }
                   { friend class BMessageFilter }
                   Procedure _ReservedHandler2; virtual;
                   Procedure _ReservedHandler3; virtual;
                   Procedure _ReservedHandler4; virtual;
                   Procedure InitData( MName: PString );
                  { BHandler(const BHandler &) }
                  { BHandler &operator=(const BHandler &) }
                   Procedure SetLooper( Var Loop: BLooper );
                  private
                   fToken: Int32;
                   fName: PString;
                   fLooper: ^BLooper;
                   fNextHandler: ^BHandler;
                   fFilters: ^BList;
                   fObserverList: ^_ObserverList;
                   _Reserved_BHandler: packed array [ 1 .. 3 ] of LongWord;
                 End;

{---------------------------------------}
{ Looper.h - copyright 1995-98, Be Inc. }
{---------------------------------------}

    Const
      B_Looper_Port_Default_Capacity = 100;

    Type
      PBMessage = ^BMessage;
      PBMessageQueue = ^BMessageQueue;
      BLooper = Class( BHandler )
                 public
                  Constructor BLooper( _Name: PString; Priority, Port_Capacity: LongInt );
                  Destructor finishBLooper; virtual;
                 { Archiving }
                  Constructor BLooper( Var Data: BMessage );
                  Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                  Function Archive( Var Data: BMessage; Deep: Bool ): Status_T; virtual; {const}
                 { Message transmission }
                  Function PostMessage( Command: LongWord ): Status_T;
                  Function PostMessage( Var Message: BMessage ): Status_T;
                  Function PostMessage( Command: LongWord; Var Handler, Reply_To: BHandler ): Status_T;
                  Function PostMessage( Var Message: BMessage; Var Handler, Reply_To: BHandler ): Status_T;
                  Procedure DispatchMessage( Var Message: BMessage; Var Handler: BHandler ); virtual;
                  Procedure MessageReceieved( Var Msg: BMessage ); virtual;
                  Function CurrentMessage: PBMessage; {const}
                  Function DetachCurrentMessage: PBMessage;
                  Function MessageQueue: PBMessageQueue; {const}
                  Function IsMessageWaiting: Bool; {const}
                 { Message handlers }
                  Procedure AddHandler( Var Handler: BHandler );
                  Function RemoveHandler( Var Handler: BHandler ): Bool;
                  Function CountHandlers: LongInt; {const}
                  Function HandlerAt( Index: Int32 ): PBHandler; {const}
                  Function IndexOf( Var Handler: BHandler ): Int32; {const}
                  Function PreferredHandler: PBHandler; {const}
                  Procedure SetPReferredHandler( Var Handler: BHandler );
                 { Loop control }
                  Function Run: Thread_Id; virtual;
                  Procedure Quit; virtual;
                  Function QuitRequested: Bool; virtual;
                  Function Lock: Bool;
                  Procedure Unlock;
                  Function IsLocked: Bool; {const}
                  Function LockWithTimeout( TimeOut: BigTime_T ): Status_T;
                  Function Thread: Thread_Id; {const}
                  Function Team: Team_Id; {const}
                  Function LooperForThread( TID: Thread_ID ): PBLooper; {static}
                 { Loop debugging }
                  Function LockingThread: Thread_Id; {const }
                  Function CountLocks: Int32; {const}
                  Function CountLockRequests: Int32; {const}
                  Function Sem: Sem_Id; {const}
                 { Scripting }
                  Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; MProperty: PString ): PBHandler;
                  Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                 { Message filters (also see BHandler). }
                  Procedure AddCommonFilter( Var Filter: BMessageFilter ); virtual;
                  Function RemoveCommonFilter( Var Filter: BMessageFilter ): Bool; virtual;
                  Procedure SetCommonFilter( Var Filter: BList ); virtual;
                  Function CommonFilterList: PBList; {const}
                 { Private or reserved }
                  Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                 protected
                  { called from overridden task_looper }
                  Function MessageFromPort( Data: BigTime_T ): PBMessage;
                 private
                  { _inherited: BHandler }
                  { friend class BWindow }
                  { friend class BApplication }
                  { friend class BMessenger }
                  { friend class BView }
                  { friend class BHandler }
                  { friend port_id _get_looper_port_(const BLooper *) }
                  { friend status_t _safe_get_server_token_(const BLooper *, int32 *) }
                  { friend team_id  _find_cur_team_id_() }
                  Procedure _ReservedLooper1; virtual;
                  Procedure _ReservedLooper2; virtual;
                  Procedure _ReservedLooper3; virtual;
                  Procedure _ReservedLooper4; virtual;
                  Procedure _ReservedLooper5; virtual;
                  Procedure _ReservedLooper6; virtual;
                 { BLooper(const BLooper &) }
                 { BLooper &operator=(const BLooper &) }
                 { BLooper(int32 priority, port_id port, const char *name) }
                  Function _PostMessage( Var Msg: BMessage; Var Handler, Reply_To: BHandler ): Status_T;
                  Function _Lock( Var Loop: BLooper; Port: Port_Id; TimeOut: BigTime_T ): Status_T; {static}
                  Function _LockComplete( Var Loop: BLooper; Old: Int32; This_TID: Thread_ID; _Sem: Sem_Id; TimeOut: BigTime_T ): Status_T; {static}
                  Procedure InitData;
                  Procedure InitData( _Name: PString; Prio, Compacity: Int32 );
                  Procedure AddMessage( Var MSG: BMessage );
                  Procedure _AddMessagePriv( Var MSG: BMessage );
                  Function _Task0_( Var Arg ): Status_T; {static}
                  Function ReadRawFromPort( Var Code: Int32; TOut: BigTime_T ): Pointer;
                  Function ReadMessageFromPort( TOut: BigTime_T ): PBMessage;
                  Function ConvertToMessage( Var Raw; Code: Int32 ): PBMessage; virtual;
                  Procedure Task_Looper; virtual;
                  Procedure Go_Quit_Requested( Var Msg: BMessage );
                  Function AssertLocked: Bool; {const }
                  Function Top_Level_Filter( Var Msg: BMessage; Var T: BHandler ): PBHandler;
                  Function Handler_Only_Filter( Var Msg: BMessage; Var T: BHandler ): PBHandler;
                  Function Apply_Filters( Var List: BList; Var Msg: BMessage; Var Target: BHandler ): PBHandler;
                  Procedure Check_Lock;
                  Function Resolve_Spcifier( Var Target: BHandler; Var Msg: BMessage ): PBHandler;
                  Procedure UnLockFully;
                 private
                  sLooperID,
                  sLooperListSize,
                  sLooperCount: LongWord; {static}
                  sLooperList: Pointer; {static}
                  sLooperListLock: BLocker; {static}
                  sTeamID: Team_Id; {static}
                  Procedure AddLooper( Var L: BLooper ); {static}
                  Function IsLooperValid( Var L: BLooper ): Bool; {static}
                  Procedure RemoveLooper( Var L: BLooper ); {static}
                  Procedure GetLooperList( Var List: BList ); {static}
                  Function LooperForName( _Name: PString ): PBLooper; {static}
                  Function LooperForPort( Port: Port_Id ): PBLooper; {static}
                 private
                  fLooperID: LongWord;
                  fQueue: ^BMessageQueue;
                  fLastMessage: ^BMessage;
                  fMsgPort: Port_Id;
                  fAtomicCount: LongInt;
                  fLockSem: Sem_Id;
                  fOwnerCount: LongInt;
                  fOwner,
                  fTaskID: Thread_Id;
                  _Unused1: LongWord;
                  fInitPriority: LongInt;
                  fPreferred: ^BHandler;
                  fHandlers: BList;
                  fCommonFilters: ^BList;
                  fTerminating,
                  fRunCalled: Bool;
                  fCachedPid: Thread_ID;
                  fCachedStack: Size_T;
                  fMsgBuffer: Pointer;
                  fMsgBufferSize: Size_T;
                  _reserved_BLooper: packed array [ 1 .. 6 ] of LongWord;
                End;

{----------------------------------------}
{ Window.h - copyright 1992-1998, Be Inc }
{----------------------------------------}

    Const
     { enum window_type }
      B_UnTyped_Window = 0;
      B_Titled_Window = 1;
      B_Modal_Window = 3;
      B_Document_Window = 11;
      B_Bordered_Window = 20;
      B_Floating_Window = 21;
     { enum window_look }
      B_Titled_Window_Look = 1;
      B_Modal_Window_Look = 3;
      B_Floating_Window_Look = 7;
      B_Document_Window_Look = 11;
      B_No_Border_Window_Look = 19;
      B_Bordered_Window_Look = 20;
     { enum window_feel }
      B_Normal_Window_Feel = 0;
      B_Modal_App_Window_Feel = 1;
      B_Modal_Subset_Window_Feel = 2;
      B_Modal_All_Window_Feel = 3;
      B_Floating_App_Window_Feel = 4;
      B_Floating_Supset_Window_Feel = 5;
      B_Floating_All_Window_Feel = 6;
     { enum window_alignment }
      B_Byte_Alignment = 0;
      B_Pixel_Alignment = 1;
     { other }
      B_Not_Movable = $1;
      B_Not_Closable = $20;
      B_Not_Zoomable = $40;
      B_Not_Minimizable = $4000;
      B_Not_Resizable = $2;
      B_Not_H_Resizable = $4;
      B_Not_V_Resizable = $8;
      B_Avoid_Front = $80;
      B_Avoid_Focus = $2000;
      B_Will_Accept_First_Click = $10;
      B_Outline_Resize = $1000;
      B_No_Workspace_Activation = $100;
      B_Not_Anchored_On_Activate = $20000;
      B_Asynchronous_Controls = $80000;
      B_Quit_On_Window_Close = $100000;
      B_Current_Workspace = 0;
      B_All_Workspaces = $FFFFFFFF;

   Type
     Window_Type = LongInt;
     Window_Look = LongInt;
     Window_Feel = LongInt;
     Window_Alignment = LongInt;
    { _Cmd_Key_ = Structure; } {temp}
    { _View_Attr_ = Structure; } {temp}
     P_Cmd_Key_ = Pointer; {^_Cmd_Key} {temp}
     P_View_Attr_ = Pointer; {^_View_Attr_} {temp}
     PBView = ^BView;
     PBButton = ^BButton;
     PBMenuBar = ^BMenuBar;
     PBMessageRunner = ^BMessageRunner;
     BWindow = Class( BLooper )
                Public
                 Constructor BWindow( Frame: BRect; Title: PString; WType: Window_Type; Flags, WorkSpace: LongWord );
                 Constructor BWindow( Frame: BRect; Title: PString; Look: Window_Look; Feel: Window_Feel; Flags, WorkSpace: LongWord );
                 Destructor finishBWindow; virtual;
                 Constructor BWindow( Var Data: BMessage );
                 Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                 Function Archive( Var Data: BMessage; Deep: Bool ): Status_T; {const} virtual;
                 Procedure Quit; virtual;
                 Procedure Close; {inline}
                 Procedure AddChild( Var Child, Before: BView );
                 Function RemoveChild( Var Child: BView ): Bool;
                 Function CountChilder: Int32; { const }
                 Function ChildAt( Index: Int32 ): PBView; { const }
                 Procedure DispatchMessage( Var Message: BMessage; Var Handler: BHandler ); virtual;
                 Procedure MessageReceived( Var Message: BMessage ); virtual;
                 Procedure FrameMoved( New_Position: BPoint ); virtual;
                 Procedure WorkSpacesChanged( Old_WS, New_WS: LongWord ); virtual;
                 Procedure WorkSpaceActivated( WS: LongInt; State: Bool ); virtual;
                 Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                 Procedure Minimize( _Minimize: Bool ); virtual;
                 Procedure Zoom( Rec_Position: BPoint; Rec_Width, Rec_Height: Float ); virtual;
                 Procedure Zoom;
                 Procedure SetZoomLimits( Max_H, Max_V: Float );
                 Procedure ScreenChanged( Screen_Size: BRect; Depth: Color_Space ); virtual;
                 Procedure SetPulseRate( Rate: BigTime_T );
                 Function PulseRate: BigTime_T; {const;}
                 Procedure AddShortCut( Key, Modifiers: LongWord; Var MSG: BMessage );
                 Procedure AddShortCut( Key, Modifiers: LongWord; Var MSG: BMessage; Var Target: BHandler );
                 Procedure RemoveShortCut( Key, Modifiers: LongWord );
                 Procedure SetDefaultButton( Var Button: BButton );
                 Function DefaultButton: PBButton; {const}
                 Procedure MenusBeginning; virtual;
                 Procedure MenusEnded; virtual;
                 Function NeedsUpdate: bool; {const}
                 Procedure UpdateIfNeeded;
                 Function FindView( View_Name: PString ): PBView; {const}
                 Function FindView( Stuff: BPoint ): PBView; {const}
                 Function CurrentFocus: BView; {const}
                 Procedure Activate( Value: Bool );
                 Procedure WindowActivated( State: Bool ); virtual;
                 Procedure ConvertToScreen( Var Pt: BPoint );{const}
                 Function _ConvertToScreen( Pt: BPoint ): BPoint; {const}
                 Procedure ConvertFromScreen( Var Pt: BPoint ); {const}
                 Function _ConvertFromScreen( Pt: BPoint ): BPoint; {const}
                 Procedure ConvertToScreen( Var Rect: BRect ); {const}
                 Function _ConvertToScreen( Rect: BRect ): BRect; {const}
                 Procedure ConvertFromScreen( Var Rect: BRect ); {const}
                 Function _ConvertFromScreen( Rect: BRect ): BRect; {const}
                 Procedure MoveBy( Dx, Dy: Float );
                 Procedure MoveTo( Stuff: BPoint );
                 Procedure MoveTo( X, Y: Float );
                 Procedure ResizeBy( Dx, Dy: Float );
                 Procedure ResizeTo( Width, Height: Float );
                 Procedure Show; virtual;
                 Procedure Hide; virtual;
                 Function IsHidden: Bool; {const}
                 Function IsMinimized: Bool; {const}
                 Procedure Flush; {const}
                 Procedure Sync; {const}
                 Function SendBehind( ): Status_T;
                 Procedure DisableUpdates;
                 Procedure EnableUpdates;
                 Procedure BeginViewTranaction;
                 Procedure EndViewTransaction;
                 Function Bounds: BRect; {const}
                 Function Frame: BRect; {const}
                 Function Title: PString;
                 Procedure SetTitle( NewTitle: PString );
                 Function IsFront: Bool; {const}
                 Function IsActive: Bool; {const}
                 Procedure SetKeyMenuBar( Var Bar: BMenuBar );
                 Function KeyMenuBar: PBMenuBar; {const}
                 Procedure SetSizeLimits( Min_H, Max_H, Min_V, Max_V: Float );
                 Procedure GetSizeLimits( Var Min_H, Max_H, Min_V, Max_V: Float );
                 Function Workspaces: LongWord; {const}
                 Procedure SetWorkspaces( Stuff: LongWord );
                 Function LastMouseMovedView: PBView; {const}
                 Function ResolveSpecifier( Var MSG: BMessage; Index: LongInt; Var Specifier: BMessage; Form: LongInt; NewProperty: PString ): PBHandler; virtual;
                 Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                 Function AddToSubset( Var Window: BWindow ): Status_T;
                 Function RemoveFromSubset( Var Window: BWindow ): Status_T;
                 Function Perform( D: Perform_Code; Var Arg ): Status_T;
                 Function SetType( WType: Window_Type ): Status_T;
                 Function WType: Window_Type; {const}
                 Function SetLook( Look: Window_Look ): Status_T;
                 Function Look: Window_Look; {const}
                 Function SetFeel( Feel: Window_Feel ): Status_T;
                 Function Feel: Window_Feel; {const}
                 Function SetFlags( Flags: LongWord ): Status_T;
                 Function Flags: LongWord; {const}
                 Function IsModal: Bool; {const}
                 Function IsFloating: Bool; {const}
                 Function SetWindowAlignment( Mode: Window_Alignment; H, HOffset, Width, WidthOffset, V, VOffset, Height, HeightOffset: LongInt ): Status_T;
                 Function GetWindowAlignment( Var Mode: Window_Alignment; Var H, HOffset, Width, WidthOffset, V, VOffset, Height, HeightOffset: LongInt ): Status_T; {const}
                 Function QuitRequested: Bool; virtual;
                 Function Run: Thread_Id; virtual;
                private
                { BLooper: inherited; }
                { BApplication: friend Class }
                { BBitmap: friend Class }
                { BScrollBar: friend Class }
                { BView: friend Class }
                { BMenuItem: friend Class }
                { BWindowScreen: friend Class }
                { BDirectWindow: friend Class }
                { BFilePanel friend Class }
                { _CEventPort_ friend Class }
                { Procedure friend _Set_Menu_Sem_( Var W: BWindow; Sem: Sem_Id ); }
                { Function friend _Safe_Get_Server_Token_( Var Self: BLooper; Var Data: LongInt ): Status_T; }
                 Procedure _ReservedWindow1; virtual;
                 Procedure _ReservedWindow2; virtual;
                 Procedure _ReservedWindow3; virtual;
                 Procedure _ReservedWindow4; virtual;
                 Procedure _ReservedWindow5; virtual;
                 Procedure _ReservedWindow6; virtual;
                 Procedure _ReservedWindow7; virtual;
                 Procedure _ReservedWindow8; virtual;
                { BWindow() }
                { BWindow(BWindow &) }
                { BWindow &operator=(BWindow &) }
                { BWindow(BRect frame, color_space depth, uint32 bitmapFlags, int32 rowBytes) }
                 Procedure InitData( NewFrame: BRect; NewTitle: PString; NewLook: Window_Look; NewFeel: Window_Feel; NewFlags, Workspace: LongWord );
                 Function ArchiveChildren( Var Data: BMessage; Deep: Bool ): Status_T; {const}
                 Function UnarchiveChildren( Var Data: BMessage ): Status_T;
                 Procedure BitmapClose;
                 Procedure Task_Looper; virtual;
                 Procedure Start_Drag( Var MSG: BMessage; Token: LongInt; Offset: BPoint; Track_Rect: BRect; Var Reply_To: BHandler );
                 Procedure Start_Drag( Var MSG: BMessage; Token: LongInt; Offset: BPoint; Bitmap_Token: LongInt; DragMode: Drawing_Mode; Var Reply_To: BHandler );
                 Procedure View_Builder( Var A_View: BView );
                 Procedure Attach_Builder( Var A_View: BView );
                 Procedure Detach_Builder( Var A_View: BView );
                 Function Get_Server_Token: LongInt; {const}
                 Function Extract_Drop( Var An_Event: BMessage; Var Target: PBHandler ): PBMessage;
                 Procedure MoveSize( Opcode: LongWord; H, V: Float );
                 Function ReadMessageFromPort( TOut: BigTime_T ): PBMessage;
                 Function MessagesWaiting: LongInt;
                 Procedure Handle_Activate( Var An_Event: BMessage );
                 Procedure Do_View_Frame( Var An_Event: BMessage );
                 Procedure Do_Value_Change( Var An_Event: BMessage; Var Handler: BHandler );
                 Procedure Do_Mouse_Down( Var An_Event: BMessage; Var Target: BView );
                 Procedure Do_Mouse_Moved( Var An_Event: BMessage; Var Target: BView );
                 Procedure Do_Key_Down( Var An_Event: BMessage; Var Handler: BHandler );
                 Procedure Do_Key_Up( Var An_Event: BMessage; Var Handler: BHandler );
                 Procedure Do_Menu_Event( Var An_Event: BMessage );
                 Procedure Do_Draw_Views;
                 Function ConvertToMessage( Var Raw; Code: LongInt ): PBMessage; virtual;
                 Function AllocShortCut( Key, Modifiers: LongWord ): P_Cmd_Key_;
                 Function FindShortCut( Key, Modifiers: LongWord ): P_Cmd_Key_;
                 Procedure AddShortCut( Key, Modifiers: LongWord; Var Item: BMenuItem );
                 Procedure Post_Message( Var Message: BMessage );
                 Procedure SetLocalTitle( New_Title: PString );
                 Procedure Enable_Pulsing( Enable: Bool );
                 Function Determine_Target( Var Msg: BMessage; Var Target: BHandler; Pref: Bool ): PBHandler;
                 Procedure Kb_Navigate;
                 Procedure Navigate_to_Next( Direction: LongInt; Group: Bool );
                 Procedure Set_Focus( Var Focus: BView; Notify_Input_Server: Bool );
                 Function Inupdate: Bool;
                 Procedure DequeueAll;
                 Function Find_Token_And_Handler( Var MSG, BMessage; Var Token: LongInt; Var Handler: PBHandler ): Bool;
                 Function Compose_Type( The_Look: Window_Look; The_Feel: Window_Feel ): Window_Type; {const}
                 Procedure Decompose_Type( The_Type: Window_Type; Var The_Look: Window_Look; Var The_Feel: Window_Feel ); {const}
                 Procedure SetIsFilePanel( Panel: Bool );
                 Function IsFilePanel: Bool; {const}
                { 3 deprecated calls }
                 Procedure AddFloater( Var A_Floating_Window: BWindow );
                 Procedure RemoveFloater( Var A_Floating_Window: BWindow );
                 Function WindowType: Window_Type; {const}
                private
                 fTitle: PString;
                 Server_Token: LongInt;
                 fInUpdate,
                 F_Active: Char;
                 fShowLevel: Int16;
                 fFlags: LongWord;
                 Send_Port,
                 Receive_Port: Port_Id;
                 Top_View,
                 fFocus,
                 fLastMouseMovedView: ^BView;
                 A_Session: ^_BSession_;
                 fKeyMenuBar: ^BMenuBar;
                 fDefaultButton: ^BButton;
                 AccelList: BList;
                 Top_View_Token: LongInt;
                 Pulse_Enabled,
                 fViewsNeedPulse,
                 fIsFilePanel,
                 fUnused1: Bool;
                 Pulse_Rate: BigTime_T;
                 fWaitingForMenu,
                 fOffscreen: Bool;
                 fMenuSem: Sem_Id;
                 fMaxZoomH,
                 fMaxZoomV,
                 fMinWindH,
                 fMinWindV,
                 fMaxWindH,
                 fMaxWindV: Float;
                 fFrame: BRect;
                 fLook: Window_Look;
                 fCurDrawViewState: P_View_Attr_;
                 fFeel: Window_Feel;
                 fLastViewToken: LongInt;
                 fEventPort: Pointer; {^_CEventPort} {temp}
                 fPulseRunner: PBMessageRunner;
                 fCurrentFrame: BRect;
                 _Reserved_BWindow: packed array [ 1..2 ] of LongWord;
                 _More_Reserved: packed array [ 1..4 ] of LongWord;
               End;

{---------------------------------------}
{ Alert.h - copyright 1993-1998, Be Inc }
{---------------------------------------}

    Const
     { enum alert_type }
      B_Empty_Alert = 0;
      B_Info_Alert = 1;
      B_Idea_Alert = 2;
      B_Warning_Alert = 3;
      B_Stop_Alert = 4;

     { enum button spacing }
      B_Even_Spacing = 0;
      B_Offset_Spacing = 1;

    Type
      Alert_Type = LongInt;
      Button_Spacing = LongInt;
      PBTextView = ^BTextView;
      PBBitMap = ^BBitMap;
      BAlert = Class( BWindow )
                Public
                 Constructor BAlert( NewTitle, Text, Button1, Button2, Button3: PString; Width: Button_Width; AType: Alert_Type );
                 Constructor BAlert( NewTitle, Text, Button1, Button2, Button3: PString; Width: Button_Width; Spacing: Button_Spacing; AType: Alert_Type );
                 Destructor finishBAlert; virtual;
                 Constructor BAlert( Var NewArchive: BMessage );
                { Archiving }
                 Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                 Function Archive( Var Data: BMessage; Deep: Bool ): Status_T; virtual; {const}
                { BAlert guts }
                 Procedure SetShortCut( Button_Index: Int32; ShortCutKey: Char );
                 Function ShortCut( Button_Index: Int32 ): Char; {const}
                 Function Go: Int32; { synchronous }
                 Function Go( Var Invoker: BInvoker ): Status_T; { asynchronous }
                 Procedure MessageReceived( Var An_Event: BMessage ); virtual;
                 Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                 Function ButtonAt( Index: Int32 ): PBButton; {const}
                 Function TextView: PBTextView; {const}
                 Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; mProperty: PString ): PBHandler; virtual;
                 Function GetSupportedSuites( Var Data: BMessage ): Status_T; Virtual;
                 Procedure DispatchMessage( Var Msg: BMessage; Var Handler: BHandler ); virtual;
                 Procedure Quit; virtual;
                 Function QuitRequested: Bool; virtual;
                 Function AlertPosition( Width, Height: Float ): BPoint; {static}
                { Private or reserved }
                 Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                Private
                { _BAlert_Filter_: friend Class }
                 Procedure _ReservedAlert1; virtual;
                 Procedure _ReservedAlert2; virtual;
                 Procedure _ReservedAlert3; virtual;
                 Procedure InitObject( Text, Button1, Button2, Button3: PString; Width: Button_Width; Spacing: Button_Spacing; AType: Alert_Type );
                 Function InitIcon: PBBitmap;
                private
                 fAlertSem: Sem_Id;
                 fAlertVal: Int32;
                 fButtons: packed array [ 1 .. 3 ] of ^BButton;
                 fTextView: ^BTextView;
                 fKeys: packed array [ 1 .. 3 ] of Char;
                 fMsgType: Alert_Type;
                 fButtonWidth: Button_Width;
                 fInvoker: ^BInvoker;
                 _Reserved_BAlert: packed array [ 1 .. 4 ] of LongWord;
               End;

{-----------------------------------------}
{ DataIO.h - Copyright 1993-1998, Be Inc. }
{-----------------------------------------}

    Type
      BDataIO = Class
                 public
                  Constructor BDataIO;
                  Destructor finishBDataIO; virtual;
                  Function Read( Var Buffer; Size: Size_T ): sSize_T; {=0}
                  Function Write( const Buffer; Size: Size_T ): sSize_T; {=0}
                 private
                  Procedure _ReservedDataIO1; virtual;
                  Procedure _ReservedDataIO2; virtual;
                  Procedure _ReservedDataIO3; virtual;
                  Procedure _ReservedDataIO4; virtual;
                 {$IfNDef _PR3_Compatible_}
                  Procedure _ReservedDataIO5; virtual;
                  Procedure _ReservedDataIO6; virtual;
                  Procedure _ReservedDataIO7; virtual;
                  Procedure _ReservedDataIO8; virtual;
                  Procedure _ReservedDataIO9; virtual;
                  Procedure _ReservedDataIO10; virtual;
                  Procedure _ReservedDataIO11; virtual;
                  Procedure _ReservedDataIO12; virtual;
                 {$EndIf}
                  Constructor BDataIO( Const Data: BDataIO );
                 { BDataIO &operator=(const BDataIO &) }
                 private
                  _Reserved_BDataIO: packed array[ 1..2 ] of Int32;
                End;
      BPositionIO = Class( BDataIO )
                     public
                      Constructor BPositionIO;
                      Destructor finishBPositionIO; virtual;
                      Function Read( Var Buffer; Size: Size_T ): sSize_T; virtual;
                      Function Write( const Buffer; Size: Size_T ): sSize_T; virtual;
                      Function ReadAt( Pos: Off_T; Var Buffer; Size: Size_T ): sSize_T; {=0} virtual;
                      Function WriteAt( Pos: Off_T; const Buffer; Size: Size_T ): sSize_T; {=0} virtual;
                      Function Seek( Position: Off_T; Seek_Mode: uInt32 ): Off_T; {=0} virtual;
                      Function Position: Off_T; {=0} virtual;
                      Function SetSize( Size: Off_T ): Status_T; virtual;
                     private
                      Procedure _ReservedPositionIO1; virtual;
                      Procedure _ReservedPositionIO2; virtual;
                      Procedure _ReservedPositionIO3; virtual;
                      Procedure _ReservedPositionIO4; virtual;
                     {$IfNDef _PR3_Compatible_}
                      Procedure _ReservedPositionIO5; virtual;
                      Procedure _ReservedPositionIO6; virtual;
                      Procedure _ReservedPositionIO7; virtual;
                      Procedure _ReservedPositionIO8; virtual;
                      Procedure _ReservedPositionIO9; virtual;
                      Procedure _ReservedPositionIO10; virtual;
                      Procedure _ReservedPositionIO11; virtual;
                      Procedure _ReservedPositionIO12; virtual;
                     {$EndIf}
                     private
                      _Reserved_BPositionIO: packed array [ 1 .. 2 ] of Int32;
                    End;
      BMallocIO = Class( BPositionIO )
                   public
                    Constructor BMallocIO;
                    Destructor finishBMallocIO; virtual;
                    Function ReadAt( Pos: Off_T; Var Buffer; Size: Size_T ): sSize_T; virtual;
                    Function WriteAt( Pos: Off_T; const Buffer; Size: Size_T ): sSize_T; virtual;
                    Function Seek( Pos: Off_T; Seek_Mode: UInt32 ): Off_T; virtual;
                    Function Position: Off_T; {const} virtual;
                    Function SetSize( Size: Off_T ): Status_T; virtual;
                    Procedure SetBlockSize( BlockSize: Size_T );
                    Function Buffer: Pointer; {const}
                    Function BufferLength: Size_T; {const}
                   private
                    Procedure _ReservedMallocIO1; virtual;
                    Procedure _ReservedMallocIO2; virtual;
                    Constructor BMallocIO( const Data: BMallocIO );
                   { BMallocIO &operator=(const BMallocIO &) }
                   private
                    fBlockSize,
                    fMallocSize,
                    fLength: Size_T;
                    fData: PChar;
                    fPosition: Off_T;
                    _Reserved_BMallocIO: packed array [ 0 .. 1 ] of Int32;
                  End;
      BMemoryIO = Class( BPositionIO )
                   public
                    Constructor BMemoryIO( Var P; Len: Size_T );
                    Constructor BMemoryIO( Const P: Pointer; Len: Size_T );
                    Destructor finishBMemoryIO; virtual;
                    Function ReadAt( Pos: Off_T; Var Buffer; Size: Size_T ): sSize_T; virtual;
                    Function WriteAt( Pos: Off_T; const Buffer; Size: Size_T ): sSize_T; virtual;
                    Function Seek( Pos: Off_T; Seek_Mode: UInt32 ): Off_T; virtual;
                    Function Position: Off_T; {const} virtual;
                    Function SetSize( Size: Off_T ): Status_T; virtual;
                   private
                    Procedure _ReservedMemoryIO1; virtual;
                    Procedure _ReservedMemoryIO2; virtual;
                    Constructor BMemoryIO( const Data: BMemoryIO );
                   { BMemoryIO &operator=(const BMemoryIO &) }
                   private
                    fReadOnly: Bool;
                    fBuf: PString;
                    fLen,
                    fPhys,
                    fPos: Size_T;
                    _Reserved_BMemoryIO: packed array [ 0..1 ] of Int32;
                  End;

{---------------------------------------------}
{ Flattenable.h - Copyright 1993-1998, Be Inc }
{---------------------------------------------}

    Type
      BFlattenable = Class
                      public
                       Function IsFixedSize: Bool; virtual; {const=0}
                       Function TypeCode: Type_Code; virtual; {const=0}
                       Function FlattenedSize: sSize_T; virtual; {const=0}
                       Function Flatten( Var Buffer; Size: sSize_T ): Status_T; virtual; {const=0}
                       Function AllowsTypeCode( Code: Type_Code ): Bool; virtual; {const}
                       Function Unflatten( C: type_Code; Var Buf; Size: sSize_T ): Status_T; virtual; {=0}
                       Destructor finishBFlattenable; virtual; { was a reserved virtual in R4.0 }
                      private
                       Procedure _ReservedFlattenable1;
                       Procedure _ReservedFlattenable2; virtual;
                       Procedure _ReservedFlattenable3; virtual;
                     End;

{-----------------------------------------}
{ AppDefs.h - Copyright 1993-1998, Be Inc }
{-----------------------------------------}

    Const
      B_About_Requested = '_ABR';
      B_Window_Activated = '_ACT';
      B_App_Activated = B_Window_Activated;
      B_Argv_Received = '_ARG';
      B_Quit_Requested = '_QRQ';
      B_Close_Requested = '_QRQ'; {obsolute - use B_Quit_Requested}
      B_Cancel = '_CNC';
      B_Key_Down = '_KYD';
      B_Key_Up = '_KYU';
      B_Unmapped_Key_Down = '_UKD';
      B_Unmapped_Key_Up = '_UKU';
      B_Modifiers_Changed = '_MCH';
      B_Minimize = '_WMN';
      B_Mouse_Down = '_MDN';
      B_Mouse_Moved = '_MMV';
      B_Mouse_Enter_Exit = '_MEX';
      B_Mouse_Up = '_MUP';
      B_Mouse_Wheel_Changed = '_MWC';
      B_Open_In_Workspace = '_OWS';
      B_Printer_Changed = '_PCH';
      B_Pulse = '_PUL';
      B_Ready_To_Run = '_RTR';
      B_Refs_Received = '_RRC';
      B_Release_Overlay_Lock = '_ROV';
      B_Acquire_Overlay_Lock = '_AOV';
      B_Screen_Changed = '_SCH';
      B_Value_Changed = '_VCH';
      B_View_Moved = '_VMV';
      B_View_Resized = '_VRS';
      B_Window_Moved = '_WMV';
      B_Window_Resized = '_WRS';
      B_Workspaces_Changed = '_WCG';
      B_Workspace_Activated = '_WAC';
      B_Zoom = '_WZM';
      _App_Menu_ = '_AMN';
      _Browser_Menus_ = '_BRM';
      _Menu_Event_ = '_MEV';
      _Ping_ = '_PBL';
      _Quit_ = '_QIT';
      _Volume_Mounted_ = '_NVL';
      _Volume_Unmounted_ = '_VRM';
      _Message_Dropped_ = '_MDP';
      _Dispose_Drag_ = '_DPD';
      _Menus_Done_ = '_MND';
      _Show_Drag_Handles_ = '_SDH';
      _Events_Pending_ = '_EVP';
      _Update_ = '_UPD';
      _Update_If_Needed_ = '_UPN';
      _Printer_Info_ = '_PIN';
      _Setup_Printer_ = '_SUP';
      _Select_Printer_ = '_PSL';
     { Media Kit reserves all reserved codes starting in '_TR' }
      B_Set_Property = 'PSET';
      B_Get_Property = 'PGET';
      B_Create_Property = 'PCRT';
      B_Delete_Property = 'PDEL';
      B_Count_Properties = 'PCNT';
      B_Execute_Property = 'PEXE';
      B_Get_Supported_Suites = 'SUIT';
      B_Undo = 'UNDO';
      B_Cut = 'CCUT';
      B_Copy = 'COPY';
      B_Paste = 'PSTE';
      B_Select_All = 'SALL';
      B_Save_Requested = 'SAVE';
      B_Message_Not_Understood = 'MNOT';
      B_No_Reply = 'NONE';
      B_Reply = 'RPLY';
      B_Simple_Data = 'DATA';
      B_Mime_Data = 'MIME';
      B_Archived_Object = 'ARCV';
      B_Update_Status_Bar = 'SBUP';
      B_Reset_Status_Bar = 'SBRS';
      B_Node_Monitor = 'NDMN';
      B_Query_Update = 'QUPD';
      B_Endorsable = 'ENDO';
      B_Copy_Target = 'DDCP';
      B_Move_Target = 'DDMV';
      B_Trash_Target = 'DDRM';
      B_Link_Target = 'DDLN';
      B_Input_Devices_Changed = 'IDCH';
      B_Input_Method_Event = 'IMEV';
      B_Window_Move_To = 'WDMT';
      B_Window_Move_By = 'WDMB';
      B_Silent_Relaunch = 'AREL';
      B_Observer_Notice_Change = 'NTCH';
      B_Control_Invoked = 'CIVK';
      B_Control_Modified = 'CMOD';
     { Media Kit reserves all reserved codes starting in 'TRI' }

    Var
     { Old style cursors }
      B_Hand_Cursor: PChar; external LinkLib name 'B_HAND_CURSOR';
      B_I_Beam_Cursor: PChar; external LinkLib name 'B_I_BEAM_CURSOR';
     { new style cursor }
      B_Cursor_System_Default: BCursor; external LinkLib name 'B_CURSOR_SYSTEM_DEFAULT';
      B_Cursor_I_Beam: BCursor; external LinkLib name 'B_CURSOR_I_BEAM';

{-----------------------------------------------}
{ TypeConstants.h - Copyright 1993-1998, Be Inc }
{-----------------------------------------------}

    Const
      B_Any_Type = 'ANYT';
      B_BOOL_Type = 'BOOL';
      B_Char_Type = 'CHAR';
      B_Color_8_Bit_Type = 'CLRB';
      B_Double_Type = 'DBLE';
      B_Float_Type = 'FLOT';
      B_GrayScale_8_Bit_Type = 'GRYB';
      B_Int64_Type = 'LLNG';
      B_Int32_Type = 'LONG';
      B_Int16_Type = 'SHRT';
      B_Int8_Type = 'BYTE';
      B_Message_Type = 'MSGG';
      B_Messenger_Type = 'MSNG';
      B_Mime_Type = 'MIME';
      B_Monochrome_1_Bit_Type = 'MNOB';
      B_Object_Type = 'OPTR';
      B_Off_T_Type = 'OFFT';
      B_Pattern_Type = 'PATN';
      B_Pointer_Type = 'PNTR';
      B_Point_Type = 'BPNT';
      B_Raw_Type = 'RAWT';
      B_Rect_Type = 'RECT';
      B_Ref_Type = 'RREF';
      B_RGB_32_Bit_Type = 'RGBB';
      B_RGB_Color_Type = 'RGBC';
      B_Size_T_Type = 'SIZT';
      B_SSize_T_Type = 'SSZT';
      B_String_Type = 'CSTR';
      B_Time_Type = 'TIME';
      B_UInt64_Type = 'ULLG';
      B_UInt32_Type = 'ULNG';
      B_UInt16_Type = 'USHT';
      B_UInt8_Type = 'UBYT';
      B_Media_Parameter_Type = 'BMCT';
      B_Media_Parameter_Web_Type = 'BMCW';
      B_Media_Parameter_Group_Type = 'BMCG';
     { deprecated, do not use }
      B_ASCII_Type = 'TEXT'; { use B_STRING_Type instead }
     { Obsolete; do not use }
      _Deprecated_Type_1_ = 'PATH';

   { To register your application as a handler for a specific URL type,
     mark it as a handler of the corresponding MIME type from the list
     below.  When the user clicks on a link in NetPositive that your
     application is a handler for, you will get a B_ARGV_RECEIVED message
     with the full URL as the second argument. }

    Var
      B_Url_HTTP: PString; external LinkLib name 'B_URL_HTTP'; { application/x-vnd.Be.URL.http }
      B_Url_HTTPS: PString; external LinkLib name 'B_URL_HTTPS'; { application/x-vnd.Be.URL.https }
      B_Url_FTP: PString; external LinkLib name 'B_URL_FTP'; { application/x-vnd.Be.URL.ftp }
      B_Url_Gopher: PString; external LinkLib name 'B_URL_GOPHER'; { application/x-vnd.Be.URL.gopher }
      B_Url_MailTo: PString; external LinkLib name 'B_URL_MAILTO'; { application/x-vnd.Be.URL.mailto }
      B_Url_News: PString; external LinkLib name 'B_URL_NEWS'; { application/x-vnd.Be.URL.news }
      B_Url_NNTP: PString; external LinkLib name 'B_URL_NNTP'; { application/x-vnd.Be.URL.nntp }
      B_Url_TelNet: PString; external LinkLib name 'B_URL_TELNET'; { application/x-vnd.Be.URL.telnet }
      B_Url_RLogIn: PString; external LinkLib name 'B_URL_RLOGIN'; { application/x-vnd.Be.URL.rlogin }
      B_Url_TN3270: PString; external LinkLib name 'B_URL_TN3270'; { application/x-vnd.Be.URL.tn3270 }
      B_Url_Wais: PString; external LinkLib name 'B_URL_WAIS'; { application/x-vnd.Be.URL.wais }
      B_Url_File: PString; external LinkLib name 'B_URL_FILE'; { application/x-vnd.Be.URL.file }

{------------------------------------------}
{ Statable.h - Copyright 1992-1998, Be Inc }
{------------------------------------------}

    Type
      BStatable = Class
                   public
                    Function GetStat( var St: Stat ): Status_T; virtual; {const=0}
                   { Uncached stat covers.  Convenient but inefficient. }
                    Function IsFile: Bool; {const}
                    Function IsDirectory: Bool; {const}
                    Function IsSymLink: Bool; {const}
                    Function GetNodeRef( Var Ref: Node_Ref ): Status_T; {const}
                    Function GetOwner( Var Owner: UID_T ): Status_T; {const}
                    Function SetOwner( Owner: UID_T ): Status_T;
                    Function GetGroup( Var Group: GID_T ): Status_T; {const}
                    Function SetGroup( Group: GID_T ): Status_T;
                    Function GetPermissions( Var Perms: Mode_T ): Status_T; {const}
                    Function SetPermissions( Perms: Mode_T ): Status_T;
                    Function GetSize( Var Size: Off_T ): Status_T; {const}
                    Function GetModificationTime( Var MTime: Time_T ): Status_T; {const}
                    Function SetModificationTime( MTime: Time_T ): Status_T;
                    Function GetCreationTime( Var CTime: Time_T ): Status_T; {const}
                    Function SetCreationTime( CTime: Time_T ): Status_T;
                   { Currently the same as mtime }
                    Function GetAccessTime( Var ATime: Time_T ): Status_T; {const}
                    Function SetAccessTime( ATime: Time_T ): Status_T;
                    Function GetVolumn( Var Vol: BVolume ): Status_T; {const}
                   private
                   { friend class BEntry }
                   { friend class BNode }
                   { FBC }
                    Procedure _OsSoStatable1; virtual;
                    Procedure _OsSoStatable2; virtual;
                    Procedure _OsSoStatable3; virtual;
                   private
                    _OhSoData: packed array [ 1 .. 4 ] of UInt32;
                    Function Set_Stat( Var St: Stat; What: UInt32 ): Status_T; virtual; {=0}
                  End;

{--------------------------------------}
{ Node.h - Copyright 1992-1998, Be Inc }
{--------------------------------------}

    Type
      Node_Ref = Class {struct}
                   Constructor Node_Ref;
                   Constructor Node_Ref( const Ref: Node_Ref );
                  { bool operator==(const node_ref &ref) const }
                  { bool operator!=(const node_ref &ref) const }
                  { node_ref & operator=(const node_ref &ref) }
                  public
                   Device: Dev_T;
                   Node: INO_T;
                 End;
      BNode = Class( BStatable )
               public
                Constructor BNode;
                Constructor BNode( Const Ref: Entry_Ref );
                Constructor BNode( Const Entry: BEntry );
                Constructor BNode( Path: PString );
                Constructor BNode( const Dir: BDirectory; Path: PString );
                Constructor BNode( Const Node: BNode );
                Destructor finishBNode; virtual;
                Function InitCheck: Status_T; {const}
                Function GetStat( Var St: Stat ): Status_T; virtual; {const}
                Function SetTo( Const Ref: Entry_Ref ): Status_T;
                Function SetTo( Const Entry: BEntry ): Status_T;
                Function SetTo( Path: PString ): Status_T;
                Function SetTo( Const Dir: BDirectory; Path: PString ): Status_T;
                Procedure Unset;
                Function Lock: Status_T;
                Function Unlock: Status_T;
                Function Sync: Status_T;
                Function WriteAttr( Attr: PString; CType: Type_Code; Off: Off_T; Const Buf; L: Size_T ): sSize_T;
                Function ReadAttr( Attr: PString; CType: Type_Code; Off: Off_T; Var Buf; L: Size_T ): sSize_T; {const}
                Function RemoveAttr( Attr: PString ): Status_T;
                Function RenameAttr( OldName, NewName: PString ): Status_T;
                Function GetAttrInfo( Attr: PString; Var Buf {Attr_Info} ): Status_T; {const}
                Function GetNextAttrName( Buf: PString ): Status_T;
                Function RewindAttrs: Status_T;
                Function WriteAttrString( Attr: PString; Const Data: BString ): Status_T;
                Function ReadAttrString( Attr: PString; Var Result: BString ): Status_T; {const}
               { BNode & operator=(const BNode &node) }
               { bool operator==(const BNode &node) const }
               { bool operator!=(const BNode &node) const }
                Function Dup: Integer; { don't forget to close() fd later }
               private
               { friend class BEntry }
               { friend class BVolume }
               { friend class BFile }
               { friend class BDirectory }
               { friend class BSymLink }
               { FBC }
                Procedure _RudeNode1; virtual;
                Procedure _RudeNode2; virtual;
                Procedure _RudeNode3; virtual;
                Procedure _RudeNode4; virtual;
                Procedure _RudeNode5; virtual;
                Procedure _RudeNode6; virtual;
               private
                _RudeData: packed array [ 1..4 ] of UInt32;
                Function Set_Fd( Fd: Integer ): Status_T;
                Procedure Close_Fd; virtual;
                Function Clear_Virtual: Status_T;
                Function Clear: Status_T;
                Function Set_Stat( Const St: Stat; What: UInt32 ): Status_T; virtual;
                Function Set_To( Const Ref: Entry_Ref; Traverse: Bool {=false} ): Status_T;
                Function Set_To( Const Entry: BEntry; Traverse: Bool {=false} ): Status_T;
                Function Set_To( Path: PString; Traverse: Bool {=false} ): Status_T;
                Function Set_To( Const Dir: BDirectory; Path: PString; Traverse: Bool {=false} ): Status_T;
               private
                fFd,
                fAttrFd: Integer;
                fCStatus: Status_T;
              End;

{---------------------------------------}
{ Entry.h - Copyright 1992-1998, Be Inc }
{---------------------------------------}

    Type
      Entry_Ref = Class {struct}
                    Constructor Entry_Ref;
                    Constructor Entry_Ref( Dev: Dev_T; Dir: INO_T; Name: PString );
                    Constructor Entry_Ref( Var Ref: Entry_Ref );
                    Destructor finishEntry_Ref;
                    Function Set_Name( Name: PString ): Status_T;
                   { bool operator==(const entry_ref &ref) const }
                   { bool operator!=(const entry_ref &ref) const }
                   { entry_ref & operator=(const entry_ref &ref) }
                   public
                    Device: Dev_T;
                    Directory: INO_T;
                    Name: PString;
                  End;
      BEntry = Class( BStatable )
                public
                 Constructor BEntry;
                { using BEntry(dir, nil ) will get the entry for dir }
                 Constructor BEntry( Var Dir: BDirectory; Path: PString; Traverse: Bool {=false} );
                 Constructor BEntry( Var Ref: Entry_Ref; Traverse: Bool {=false} );
                 Constructor BEntry( Path: PString; Traverse: Bool {=false} );
                 Constructor BEntry( Const Entry: BEntry );
                 Destructor finishBEntry; virtual;
                 Function InitCheck: Status_T; {const}
                 Function Exists: Bool; {const}
                 Function GetStat( Var St: Stat ): Status_T; virtual; {const}
                 Function SetTo( Const Dir: BDirectory; Path: PString; Traverse: Bool {=false} ): Status_T;
                 Function SetTo( Const Ref: Entry_Ref; Traverse: Bool {=false} ): Status_T;
                 Function SetTo( Path: PString; Traverse: Bool {=false} ): Status_T;
                 Procedure Unset;
                 Function GetRef( Var Ref: Entry_Ref ): Status_T; {const}
                 Function GetPath( Var PAth: BPath ): Status_T; {const}
                 Function GetParent( Var Entry: BEntry ): Status_T; {const}
                 Function GetParent( Var Dir: BDirectory ): Status_T; {const}
                 Function GetName( Buffer: PString ): Status_T; {const}
                 Function Rename( Path: PString; Clobber: Bool {=false} ): Status_T;
                 Function MoveTo( Var Dir: BDirectory; Path: PString; {=null} Clobber: Bool {=false} ): Status_T;
                 Function Remove: Status_T;
                { bool operator==(const BEntry &item) const }
                { bool operator!=(const BEntry &item) const }
                { BEntry & operator=(const BEntry &item) }
                private
                { friend class BNode }
                { friend class BDirectory }
                { friend class BFile }
                { friend class BSymLink }
                { FBC }
                 Procedure _PennyEntry1; virtual;
                 Procedure _PennyEntry2; virtual;
                 Procedure _PennyEntry3; virtual;
                 Procedure _PennyEntry4; virtual;
                 Procedure _PennyEntry5; virtual;
                 Procedure _PennyEntry6; virtual;
                private
                 _PennyData: packed array [ 1 .. 4 ] of UInt32;
                 Function Set_Stat( Var St: Stat; What: UInt32 ): Status_T; virtual;
                 Function Move( Fd: Integer; Path: PString ): Status_T;
                 Function _Set( Fd: Integer; Path: PString; Traverse: Bool ): Status_T;
                 Function Clear: Status_T;
                private
                 fDfd: Integer;
                 fName: PChar;
                 fCStatus: Status_T;
               End;

    Function Get_Ref_For_Path( Path: PString; Var Ref: Entry_Ref ): Status_T;
      CDecl; external LinkLib name 'get_ref_for_path';

   { _IMPEXP_BE bool operator<(const entry_ref & a, const entry_ref & b) }

{-----------------------------------------}
{ Message.h - Copyright 1995-1998, Be Inc }
{-----------------------------------------}

    Const
    { Name lengths and scripting specifiers }
      B_Field_Name_Length = 255;
      B_Property_Name_Length = 255;
      B_No_Specifier = 0;
      B_Direct_Specifier = 1;
      B_Index_Specifier = 2;
      B_Reverse_Index_Specifier = 3;
      B_Range_Specifier = 4;
      B_Reverse_Range_Specifier = 5;
      B_Name_Specifier = 6;
      B_Id_Specifier = 7;
      B_Specifiers_End = 128;
     { Application-defined specifiers should start at B_Specifies_End + 1 }
      sNumReplyPorts = 3;

   { private or reserved }
    Procedure _MSG_Cache_CleanUp_;
      CDecl; external 'C' name '_msg_cache_cleanup_';

    Function _Init_Message_: Integer;
      CDecl; external 'C' name '_init_message_';

    Function _Delete_Message_: Integer;
      CDecl; external 'C' name '_delete_message_';

    Type
      PDyn_Array = ^Dyn_Array;
      Dyn_Array = packed Record
                           fNext: PDyn_Array;
                           fType: UInt32;
                           fNameLength: UInt8; {UChar}
                           FName: Char; { char fName[1] }
                         End;
      PVar_Chunk = ^Var_Chunk;
      Var_Chunk = packed Record
                           fDataSize: Int32;
                           fData: Char; { char fData[1] }
                         End;
      Dyn_Array_Type = packed Record
                                fLogicalBytes,
                                fPhysicalBytes,
                                fChunkSize,
                                fCount,
                                fEntryHdrSize: Int32;
                              End;
      BMessage = Class
                  public
                   What: UInt32;
                   Constructor BMessage;
                   Constructor BMessage2( NewWhat: UInt32 );
                   Constructor BMessage3( Const A_Message: BMessage );
                   Destructor finishBMessage; virtual;
                  { BMessage &operator=(const BMessage &msg) }
                  { Statistics and misc info }
                   Function GetInfo( TypeRequested: Type_Code; Which: Int32; Var Name: PString; Var TypeReturned: Type_Code; Var Count: Int32 {=null} ): Status_T; {const}
                   Function GetInfo( Name: PString; Var CType: Type_Code; Var C: Int32 {=0} ): Status_T; {const}
                   Function GetInfo( Name: PString; Var CType: Type_Code; Var Fixed_Size: Bool ): Status_T; {const}
                   Function CountNames( CType: Type_Code ): Int32; {const}
                   Function IsEmpty: Bool; {const}
                   Function IsSystem: Bool; {const}
                   Function IsReply: Bool; {const}
                   Procedure PrintToStream; {const}
                   Function Rename( Old_Entry, New_Entry: PString ): Status_T;
                  { Delivery info }
                   Function WasDelivered: Bool; {const}
                   Function IsSourceWaiting: Bool; {const}
                   Function IsSourceRemote: Bool; {const}
                   Function ReturnAddress: BMessenger; {const}
                   Function Previous: PBMessage; {const}
                   Function WasDropped: Bool; {const}
                   Function DropPoint( Var Offset: BPoint {=null} ): BPoint; {const}
                  { Replying }
                   Function SendReply( Command: UInt32; Var Reply_To: BHandler {=Null} ): Status_T;
                   Function SendReply( Var The_Reply: BMessage; Var Reply_To: BHandler; {=null} TimeOut: BigTime_T {=BInfinite_TimeOut} ): Status_T;
                   Function SendReply( Var The_Reply: BMessage; Reply_To: BMessenger; TimeOut: BigTime_T {=B_Infinite_TimeOut} ): Status_T;
                   Function SendReply( Command: UInt32; Var Reply_To_Reply: BMessage ): Status_T;
                   Function SendReply( Var The_Reply: BMessage; Var Reply_To_Reply: BMessage; Send_TimeOut, Reply_TimeOut: BigTime_T {=BInfinite_TimeOut} ): Status_T;
                  { Flattening data }
                   Function FlattenedSize: sSize_T; {const}
                   Function Flatten( Buffer: PString; Size: sSize_T ): Status_T; {const}
                   Function Flatten( Var Stream: BDataIO; Var Size: sSize_T{=null} ): Status_T; {const}
                   Function Unflatten( Flat_Buffer: PString ): Status_T;
                   Function Unflatten( Var Stream: BDataIO ): Status_T;
                  { Specifiers for scripting }
                   Function AddSpecifier( MProperty: PString ): Status_T;
                   Function AddSpecifier( MProperty: PString; Index: Int32 ): Status_T;
                   Function AddSpecifier( MProperty: PString; Index, Range: Int32 ): Status_T;
                   Function AddSpecifier( MProperty, Name: PString ): Status_T;
                   Function AddSpecifier( Const Specifier: BMessage ): Status_T;
                   Function SetCurrentSpecifier( Index: Int32 ): Status_T;
                   Function GetCurrentSpecifier( Var Index: Int32; Var Specifier: BMessage; {=null} Var Form: Int32; {=null} Var MProperty: PString {=null} ): Status_T; {const}
                   Function HasSpecifiers: Bool; {const}
                   Function PopSpecifier: Status_T;
                  { Adding data }
                   Function AddRect( Name: PString; A_Rect: BRect ): Status_T;
                   Function AddPoint( Name: PString; A_Point: BPoint ): Status_T;
                   Function AddString( Name, A_String: PString ): Status_T;
                   Function AddString( Name: PString; Const A_String: BString ): Status_T;
                   Function AddInt8( Name: PString; Val: Int8 ): Status_T;
                   Function AddInt16( Name: PString; Val: Int16 ): Status_T;
                   Function AddInt32( Name: PString; Val: Int32 ): Status_T;
                   Function AddInt64( Name: PString; Val: Int64 ): Status_T;
                   Function AddBool( Name: PString; A_Boolean: Bool ): Status_T;
                   Function AddFloat( Name: PString; A_Float: Float ): Status_T;
                   Function AddDouble( Name: PString; A_Double: Double ): Status_T;
                   Function AddPointer( Name: PString; Ptr: Pointer ): Status_T;
                   Function AddMessenger( Name: PString; Messenger: BMessenger ): Status_T;
                   Function AddRef( Name: PString; Var Ref: Entry_Ref ): Status_T;
                   Function AddMessage( Name: PString; Var MSG: BMessage ): Status_T;
                   Function AddFlat( Name: PString; Var Obj: BFlattenable; Count: Int32 {=1} ): Status_T;
                   Function AddData( Name: PString; CType: Type_Code; Var Data; NumBytes: sSize_T; Is_Fixed_Size: Bool; {=true} Count: Int32 {=1} ): Status_T;
                  { Removing data }
                   Function RemoveData( Name: PString; Index: Int32 {=0} ): Status_T;
                   Function RemoveName( Name: PString ): Status_T;
                   Function MakeEmpty: Status_T;
                  { Finding data }
                   Function FindRect( Name: PString; Var Rect: BRect ): Status_T; {const}
                   Function FindRect( Name: PString; Index: Int32; Var Rect: BRect ): Status_T; {const}
                   Function FindPoint( Name: PString; Var Pt: BPoint ): Status_T; {const}
                   Function FindPoint( Name: PString; Index: Int32; Var Pt: BPoint ): Status_T; {const}
                   Function FindString( Name: PString; Var Str: PString ): Status_T; {const}
                   Function FindString( Name: PString; Index: Int32; Var Str: PString ): Status_T; {const}
                   Function FindString( Name: PString; Var Str: BString ): Status_T; {const}
                   Function FindString( Name: PString; Index: Int32; Var Str: BString ): Status_T; {const}
                   Function FindInt8( Name: PString; Var Value: Int8 ): Status_T; {const}
                   Function FindInt8( Name: PString; Index: Int32; Var Val: Int8 ): Status_T; {const}
                   Function FindInt16( Name: PString; Var Value: Int16 ): Status_T; {const}
                   Function FindInt16( Name: PString; Index: Int32; Var Val: Int16 ): Status_T; {const}
                   Function FindInt32( Name: PString; Var Value: Int32 ): Status_T; {const}
                   Function FindInt32( Name: PString; Index: Int32; Var Val: Int32 ): Status_T; {const}
                   Function FindInt64( Name: PString; Var Value: Int64 ): Status_T; {const}
                   Function FindInt64( Name: PString; Index: Int32; Var Val: Int64 ): Status_T; {const}
                   Function FindBool( Name: PString; Var Value: Bool ): Status_T; {const }
                   Function FindBool( Name: PString; Index: Int32; Var Value: Bool ): Status_T; {const }
                   Function FindFloat( Name: PString; Var F: Float ): Status_T; {const}
                   Function FindFloat( Name: PString; Index: Int32; Var F: Float ): Status_T; {const}
                   Function FindDouble( Name: PString; Var D: Double ): Status_T; {const}
                   Function FindDouble( Name: PString; Index: Int32; Var D: Double ): Status_T; {const}
                   Function FindPointer( Name: PString; Var Ptr: Pointer ): Status_T; {const}
                   Function FindPointer( Name: PString; Index: Int32; Var Ptr: Pointer ): Status_T; {const}
                   Function FindMessenger( Name: PString; Var M: BMessenger ): Status_T; {const}
                   Function FindMessenger( Name: PString; Index: Int32; Var M: BMessenger ): Status_T; {const}
                   Function FindRef( Name: PString; Var Ref: Entry_Ref ): Status_T; {const}
                   Function FindRef( Name: PString; Index: Int32; Var Ref: Entry_Ref ): Status_T; {const}
                   Function FindMessage( Name: PString; Var MSG: BMessage ): Status_T; {const}
                   Function FindMessage( Name: PString; Index: Int32; Var MSG: BMessage ): Status_T; {const}
                   Function FindFlat( Name: PString; Var Obj: BFlattenable ): Status_T; {const}
                   Function FindFlat( Name: PString; Index: Int32; Var Obj: BFlattenable ): Status_T; {const}
                   Function FindData( Name: PString; CType: Type_Code; Var Data; Var NumBytes: sSize_T ): Status_T; {const}
                   Function FindData( Name: PString; CType: Type_Code; Index: Int32; Var Data; Var NumBytes: sSize_T ): Status_T; {const}
                  { Replacing data }
                   Function ReplaceRect( Name: PString; A_Rect: BRect ): Status_T;
                   Function ReplaceRect( Name: PString; Index: Int32; A_Rect: BRect ): Status_T;
                   Function ReplacePoint( Name: PString; A_Point: BPoint ): Status_T;
                   Function ReplacePoint( Name: PString; Index: Int32; A_Point: BPoint ): Status_T;
                   Function ReplaceString( Name, DString: PString ): Status_T;
                   Function ReplaceString( Name: PString; Index: Int32; DString: PString ): Status_T;
                   Function ReplaceString( Name: PString; Var DString: BString ): Status_T;
                   Function ReplaceString( Name: PString; Index: Int32; Var DString: BString ): Status_T;
                   Function ReplaceInt8( Name: PString; Val: Int8 ): Status_t;
                   Function ReplaceInt8( Name: PString; Index: Int32; Val: Int8 ): Status_t;
                   Function ReplaceInt16( Name: PString; Val: Int16 ): Status_t;
                   Function ReplaceInt16( Name: PString; Index: Int32; Val: Int16 ): Status_t;
                   Function ReplaceInt32( Name: PString; Val: Int32 ): Status_t;
                   Function ReplaceInt32( Name: PString; Index, Val: Int32 ): Status_t;
                   Function ReplaceInt64( Name: PString; Val: Int64 ): Status_t;
                   Function ReplaceInt64( Name: PString; Index: Int32; Val: Int64 ): Status_t;
                   Function ReplaceBool( Name: PString; A_Bool: Bool ): Status_T;
                   Function ReplaceBool( Name: PString; Index: Int32; A_Bool: Bool ): Status_T;
                   Function ReplaceFloat( Name: PString; A_Float: Float ): Status_T;
                   Function ReplaceFloat( Name: PString; Index: Int32; A_Float: Float ): Status_T;
                   Function ReplaceDouble( Name: PString; A_Double: Double ): Status_T;
                   Function ReplaceDouble( Name: PString; Index: Int32; A_Double: Double ): Status_T;
                   Function ReplacePointer( Name: PString; Const Ptr: Pointer ): Status_T;
                   Function ReplacePointer( Name: PString; Index: Int32; Const Ptr: Pointer ): Status_T;
                   Function ReplaceMessenger( Name: PString; Messenger: BMessenger ): Status_T;
                   Function ReplaceMessenger( Name: PString; Index: Int32; Msngr: BMessenger ): Status_T;
                   Function ReplaceRef( Name: PString; Var Ref: Entry_Ref ): Status_T;
                   Function ReplaceRef( Name: PString; Index: Int32; Var Ref: Entry_Ref ): Status_T;
                   Function ReplaceMessage( Name: PString; Var Msg: BMessage ): Status_T;
                   Function ReplaceMessage( Name: PString; Index: Int32; Var Msg: BMessage ): Status_T;
                   Function ReplaceFlat( Name: PString; Var Obj: BFlattenable ): Status_T;
                   Function ReplaceFlat( Name: PString; Index: Int32; Var Obj: BFlattenable ): Status_T;
                   Function ReplaceData( Name: PString; CType: Type_Code; Var Data; Data_Size: sSize_T ): Status_T;
                   Function ReplaceData( Name: PString; CType: Type_Code; Index: Int32; Var Data; Data_Size: sSize_T ): Status_T;
                  { void *operator new(size_t size) }
                  { void operator delete(void *ptr, size_t size) }
                  { Private, reserved or obsolete }
                   Function HasRect( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasPoint( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasString( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasInt8( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasInt16( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasInt32( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasInt64( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasBool( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasFloat( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasDouble( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasPointer( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasMessenger( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasRef( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasMessage( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function HasFlat( Data: PString; Var Data2: BFlattenable ): Bool; {const}
                   Function HasFlat( Data: PString; Data2: Int32; Var Data3: BFlattenable ): Bool; {const}
                   Function HasData( Data: PString; Data2: Type_Code; N: Int32 {=0} ): Bool; {const}
                   Function _FindRect( Data: PString; N: Int32 {=0} ): BRect; {const}
                   Function _FindPoint( Data: PString; N: Int32 {=0} ): BPoint; {const}
                   Function _FindString( Data: PString; N: Int32 {=0} ): PString; {const}
                   Function _FindInt8( Data: PString; N: Int32 {=0} ): Int8; {const}
                   Function _FindInt16( Data: PString; N: Int32 {=0} ): Int16; {const}
                   Function _FindInt32( Data: PString; N: Int32 {=0} ): Int32; {const}
                   Function _FindInt64( Data: PString; N: Int32 {=0} ): Int64; {const}
                   Function _FindBool( Data: PString; N: Int32 {=0} ): Bool; {const}
                   Function _FindFloat( Data: PString; N: Int32 {=0} ): Float; {const}
                   Function _FindDouble( Data: PString; N: Int32 {=0} ): Double; {const}
                  private
                  { friend class BMessageQueue }
                  { friend class BMessenger }
                  { friend class BApplication }
                  { friend void _msg_cache_cleanup_() }
                  { friend BMessage *_reconstruct_msg_(uint32,uint32,uint32) }
                  { friend inline void _set_message_target_(BMessage *, int32, bool) }
                  { friend inline void _set_message_reply_(BMessage *, BMessenger) }
                  { friend inline int32 _get_message_target_(BMessage *) }
                  { friend inline bool _use_preferred_target_(BMessage *) }
                  { deprecated }
                   Constructor BMessage4( Var A_Message: BMessage );
                   Procedure _ReservedMessage1; virtual;
                   Procedure _ReservedMessage2; virtual;
                   Procedure _ReservedMessage3; virtual;
                   Procedure Init_Data;
                   Function Flatten_Hdr( Var Result: UChar; Size: sSize_T; Flags: UChar ): Int32; {const}
                   Function Real_Flatten( Result: PChar; Size: sSize_T; Flags: UChar ): Status_T; {const}
                   Function Real_Flatten( Var Stream: BDataIO; Size: sSize_T; Flags: UChar ): Status_T; {const}
                   Function Stack_Flatten( Stack_Ptr: PChar; Stack_Size: sSize_T; Incl_Reply: Bool; Var Size: sSize_T {=null} ): PString; {const}
                   Function Calc_Size( Flags: UChar ): sSize_T; {const}
                   Function Calc_Hdr_Size( Flags: UChar ): sSize_T; {const}
                   Function Min_Ddr_Size: sSize_T; {const}
                   Function NFild_Data( Name: PString; CType: Type_Code; Index: Int32; Var Data: Pointer; Var Data_Size: sSize_T ): Status_T; {const}
                   Function Copy_Data( Name: PString; CType: Type_Code; Index: Int32; Var Data; Data_Size: sSize_T ): Status_T; {const}
                   Function _Send_( Port: Port_Id; Token: Int32; Preferred: Bool; TimeOut: BigTime_T; Reply_Required: Bool; Var Reply_To: BMessenger ): Status_T; {const}
                   Function Send_Message( Port: Port_Id; Port_Owner: Team_Id; Token: Int32; Preferred: Bool; Var Reply: BMessage; Send_TimeOut, Reply_TimePut: BigTime_T ): Status_T; {const}
                  private
                   NumberReplyPorts: LongInt; {sNumReplyPorts }
                   sReplyPorts: packed array [ 1.. sNumReplyPorts ] of Port_Id; {static}
                   sReplyPortInUse: packed array [ 1 .. sNumReplyPorts ] of Long; {static}
                   Function sGetCachedReplyPort: Int32; {static}
                  { friend int _init_message_() }
                  { friend int _delete_message_() }
                  private
                   sMsgCache: ^BBlockCache; {static}
                   Dyn_Array1: Dyn_Array_Type;
                   Entry_Hdr: Dyn_Array;
                   Function Da_Create( Header_Size, Chunk_Size: Int32; Fixed: Bool; nChunks: Int32 ): Pointer;
                   Function Da_Add_Data( Var DA: PDyn_Array; Var Data; Size: Int32 ): Status_T;
                   Function Da_Find_Data( Var DA: Dyn_Array; Index: Int32; Var Size: Int32 {=null} ): Pointer; {const}
                   Function Da_Delete_Data( Var PDA: PDyn_Array; Index: Int32 ): Status_T;
                   Function Da_Replace_Data( Var PDA: PDyn_Array; Index: Int32; Data: Pointer; dSize: Int32 ): Status_T;
                   Function Da_Calc_Size( Hdr_Size, ChunkSize: Int32; Is_Fixed: Bool; NChunks: Int32 ): Int32; {const}
                   Function Da_Grow( Var PDA: PDyn_Array; Increase: Int32 ): Pointer;
                   Procedure Da_Dump( Var DA: Dyn_Array );
                   Function Da_Chunk_Hdr_Size: Int32; {const} {inline}
                   Function Da_Chunk_Size( Var V: Var_Chunk ): Int32; {const} {inline}
                   Function Da_First_Chunk( Var Da: Dyn_Array ): PVar_Chunk; {const} {inline}
                   Function Da_Next_Chunk( Var V: Var_Chunk ): PVar_Chunk; {const} {inline}
                   Function Da_Chunk_Ptr( Var Data ): PVar_Chunk; {const} {inline}
                   Function Da_Pad_8( Val: Int32 ): Int32; {const} {inline}
                   Function Da_Total_Size( Var DA: Dyn_Array ): Int32; {const} {inline}
                   Function Da_Start_Of_Data( Var DA: Dyn_Array ): PChar; {inline}
                   Function Da_Is_Mini_Data( Var DA: Dyn_Array ): Bool; {const} {inline}
                   Procedure Da_Swap_Var_Sized( Var DA: Dyn_Array );
                   Procedure Da_Swap_Fixed_Size( Var DA: Dyn_Array );
                  private
                   Link: PBMessage;
                   fTarget: Int32;
                   fOriginal: PBMessage;
                   fChangeCount: UInt32;
                   fCurSpecifier: Int32;
                   fPtrOffset: UInt32;
                   _reserved_BMessage: packed array [ 1..3 ] of UInt32;
                   fEntries: Pointer;
                   fReplyTo: packed Record
                                      Port: Port_Id;
                                      Target: Int32;
                                      Team: Team_Id;
                                      Preferred: Bool;
                                    End;
                   fPreferred,
                   fReplyRequired,
                   fReplyDone,
                   fIsReply,
                   fWasDelivered,
                   fReadOnly,
                   fHasSpecifiers: Bool;
                 End;

{----------------------------------------}
{ Bitmap.h - Copyright 1992-1999, Be Inc }
{----------------------------------------}

    Const
      B_Bitmap_Clear_To_White = $1;
      B_Bitmap_Accepts_View = $2;
      B_Bitmap_Is_Area = $4;
      B_Bitmap_Is_Locked = $8 or B_Bitmap_Is_Area;
      B_Bitmap_Is_Contiguous = $10 or B_Bitmap_Is_Locked;
      B_Bitmap_Is_Offscreen = $20;
      B_Bitmap_Will_Overlay = $40 or B_Bitmap_Is_Offscreen;
      B_Bitmap_Reserve_Overlay_Channel = $80;
      B_Any_Bytes_Per_Row = -1;

    Type
      BBitmap = Class( BArchivable )
                 public
                  Constructor BBitmap( Bounds: BRect; Flags: UInt32; Depth: Color_Space; BytesPerRow: Int32; {=B_Any_Bytes_Per_Row} ScreenID: Screen_ID {=B_Main_Screen_ID } );
                  Constructor BBitmap2( Bounds: BRect; Depth: Color_Space; Accepts_Views, Need_Contiguous: Bool {=false} );
                  Constructor BBitmap3( Const Source: BBitmap; Accepts_Views, Need_Contiguous: Bool {=false} );
                  Destructor finishBBitmap; virtual;
                 { Archiving }
                  Constructor BBitmap4( Var Data: BMessage );
                  Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                  Function Archive( Var Data: BMessage; Deep: Bool {=true} ): Status_T; virtual; {const}
                  Function InitCheck: Status_T; {const}
                  Function IsValid: Bool; {const}
                  Function LockBits( Var State: UInt32 {=null} ): Status_T;
                  Procedure UnlockBits;
                  Function Area: Area_Id; {const}
                  Function Bits: Pointer; {const}
                  Function BitsLength: Int32; {const}
                  Function BytesPerRow: Int32; {const}
                  Function ColorSpace: Color_Space; {const}
                  Function Bounds: BRect; {const}
                  Procedure SetBits( Const Data; Length, Offset: Int32; CS: Color_Space );
                  Function GetOverlayRestrictions( Var Restrict: Overlay_Restrictions ): Status_T; {const}
                 { to mimic a BWindow }
                  Procedure Addchild( Var View: BView ); virtual;
                  Function RemoveChild( Var View: BView ): Bool; virtual;
                  Function CountChildren: Int32; {const}
                  Function ChildAt( Index: Int32 ): PBView; {const}
                  Function FindView( View_Name: PString ): PBView; {const}
                  Function FindView( Point: BPoint ): PBView; {const}
                  Function Lock: Bool;
                  Procedure Unlock;
                  Function IsLocked: Bool; {const}
                 { Private or reserved }
                  Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                 private
                 { friend class BView }
                 { friend class BApplication }
                 { friend void  _IMPEXP_BE _get_screen_bitmap_(BBitmap *,BRect,bool) }
                  Procedure _ReservedBitmap1; virtual;
                  Procedure _ReservedBitmap2; virtual;
                  Procedure _ReservedBitmap3; virtual;
                  Constructor BBitmap5( Const Data: BBitmap );
                 { BBitmap &operator=(const BBitmap &) }
                  Function Get_Shared_Pointer: PChar; {const}
                  Procedure Set_Bits( Offset: Long; Var Data; Length: Long );
                  Procedure Set_Bits_24( Offset: Long; Var Data; Length: Long );
                  Procedure Set_Bits_24_Local_Gray( Offset: Long; Var Data; Len: Long );
                  Procedure Set_Bits_24_Local_256( Offset: Long; Var Data; Len: Long );
                  Procedure Set_Bits_24_24( Offset: Long; Var Data; Length: Long; Big_Endian_Dest: Bool );
                  Procedure Set_Bits_8_24( Offset: Long; Var Data; Length: Long; Big_Endian_Dest: Bool );
                  Procedure Set_Bits_Gray_24( Offset: Long; Var Data; Length: Long; Big_Endian_Dest: Bool );
                  Function Get_Server_Token: Int32; {const}
                  Procedure InitObject( Frame: BRect; Depth: Color_Space; Flags: UInt32; Bytes_Per_Row: Int32; ScreenID: Screen_ID );
                  Procedure AssertPrt;
                 private
                  fBasePtr: Pointer;
                  fSize: Int32;
                  fType: Color_Space;
                  fBound: BRect;
                  fRowBytes: Int32;
                  fWindow: ^BWindow;
                  fServerToken,
                  fToken: Int32;
                  Unused: uInt8;
                  fArea,
                  fOrigArea: Area_Id;
                  fFlags: UInt32;
                  fInitError: Status_T;
                End;

{----------------------------------------}
{ Locker.h - Copyright 1993-1998, Be Inc }
{----------------------------------------}

    Type
      BLocker = Class
                 public
                  Constructor BLocker( Benaphore_Style: Bool );
                  Constructor BLocker2( Name: PString; Benephore_Style: Bool );
                  Constructor BLocker3( Name: PString; Benaphore_Style, For_IPC: Bool );
                  Constructor BLocker4;
                  Constructor BLocker5( Name: PString );
                  Destructor finishBLocker; virtual;
                  Function Lock: Bool;
                  Procedure Unlock;
                  Function IsLocked: Bool; {const}
                  Function LockWithTimeout( TimeOut: BigTime_T ): Status_T;
                 { For debugging (only!) }
                  Function LockingThread: Thread_Id; {const}
                  Function CountLocks: Int32; {const}
                  Function CountLockRequests: Int32; {const}
                  Function Sem: Sem_Id; {const}
                 private
                  Procedure InitData( Name: PString; Benaphore, IPC: Bool );
                  Function _Lock( TimeOut: BigTime_T; Var Error: Status_T ): Bool;
                 private
                  fCount: Int32;
                  fSem: Sem_Id;
                  fOwner,
                  fOwnerCount: Int32;
                 {$IfNDef _PR3_Compatible_}
                  fOwnerStack: UInt32; {mutable}
                  fCanUseStack: Int32;
                  fReserved: packed array [ 1 .. 2 ] of Int32;
                 {$EndIf}
                End;

{--------------------------------------------}
{ BlockCache.h - Copyright 1993-1998, Be Inc }
{--------------------------------------------}

    Const
      B_Object_Cache = 0;
      B_MAlloc_Cache = 1;

    Type
      BBlockCache = Class
                     public
                      Constructor BBlockCache( Cache_Size, Block_Size: Size_T; CType: UInt32 );
                      Destructor finishBBlockCache; virtual;
                      Function Get( Block_Size: Size_T ): Pointer;
                      Procedure Save( P: Pointer; Block_Size: Size_T );
                     private
                      Procedure _ReservedBlockCache1; virtual;
                      Procedure _ReservedBlockCache2; virtual;
                      Constructor BBlockCache( Const Data: BBlockCache );
                     { BBlockCache &operator=(const BBlockCache &) }
                     private
                      fCacheSize: Integer;
                      fCache: ^Pointer;
                      fMark: Integer;
                      fLock: BLocker;
                      fBlkSize: Integer;
                      fAlloc: Function( Size: Size_T ): Pointer; { void *(*fAlloc)(size_t size) }
                      fFree: Procedure( Var Data ); { void (*fFree)(void *) }
                      _Reserved_BBlockCache: packed array [ 1..2 ] of UInt32;
                    End;

{----------------------------------------}
{ endian.h - Copyright 1993-1998, Be Inc }
{----------------------------------------}

    { Definitions for byte order, according to significance of bytes, from low
      addresses to high addresses.  The value is what you get by putting '4'
      in the most significant byte, '3' in the second most significant byte,
      '2' in the second least significant byte, and '1' in the least
      significant byte. }
   {$IfDef Intel}
    Const
      __Little_Endian = 1234;
      Little_Endian = __Little_Endian;
      __Byte_Order = __Little_Endian;
      Byte_Order = __Byte_Order;
      __Big_Endian = 0;
      Big_Endian = 0;
     {$DEFINE Little_Endian}
   {$EndIf}
   {$IfDef PowerPC}
    Const
      __Big_Endian = 4321;
      Big_Endian = __Big_Endian;
      __Byte_Order = __Big_Endian;
      Byte_Order = __Byte_Order;
      __Little_Endian = 0;
      Little_Endian = 0;
     {$DEFINE Big_Endian}
   {$EndIf}
   {$IfDef PDP}
    Const
      __PDP_Endian = 3412;
      PDP_Endian = __PDP_Endian;
   {$EndIf}

   {$IfNDef Intel}
   {$IfNDef PowerPC}
   {$IfNDef PDP}
    Warning, something is wrong here!
   {$EndIf}
   {$EndIf}
   {$EndIf}

{-------------------------------------------}
{ ByteOrder.h - Copyright 1993-1998, Be Inc }
{-------------------------------------------}

    Const
     { Swap-direction constants, and swapping functions }
     { Enum Swap_Action }
      B_Swap_Host_To_LEndian = 0; {?Unspecified} {temp}
      B_Swap_Host_To_BEndian = Succ( B_Swap_Host_To_LEndian );
      B_Swap_LEndian_To_Host = Succ( B_Swap_Host_To_BEndian );
      B_Swap_BEndian_To_Host = Succ( B_Swap_LEndian_To_Host );
      B_Swap_Always = Succ( B_Swap_BEndian_To_Host );

    Type
      Swap_Action = LongInt;

    Function Swap_Data( CType: Type_Code; Var Data; Length: Size_T; Action: Swap_Action ): Status_T;
      CDecl; external LinkLib name 'swap_data';

    Function Is_Type_Swapped( CType: Type_Code ): Bool;
      Cdecl; external LinkLib name 'is_type_swapped';

   { Private implementations }

    Function __Swap_Double( Arg: Double ): Double;
      Cdecl; external 'root.so' name '__swap_double';

    Function __Swap_Float( Arg: Float ): Float;
      Cdecl; external 'root.so' name '__swap_float';

    Function __Swap_Int64( UArg: Int64 ): Int64;
      Cdecl; external 'root.so' name '__swap_int64';

    Function __Swap_Int32( UArg: UInt32 ): UInt32;
      Cdecl; external 'root.so' name '__swap_int32';

    Function __Swap_Int16( UArg: UInt16 ): UInt16;
      CDecl; external 'root.so' name '__swap_int16';

   {$IfDef Little_Endian }

   { Host is Little }
    Const
      B_Host_Is_LEndian = True; {1}
      B_Host_Is_BEndian = False; {0}

   { Host Native -> Little }

    Function B_Host_To_LEndian_Double( Arg: Double ): Double;

    Function B_Host_To_LEndian_Float( Arg: Float ): Float;

    Function B_Host_To_LEndian_Int64( Arg: Int64 ): Int64;

    Function B_Host_To_LEndian_Int32( Arg: Int32 ): UInt32;

    Function B_Host_To_LEndian_Int16( Arg: Int16 ): UInt16;

   { Host Native -> Big }

    Function B_Host_To_BEndian_Double( Arg: Double ): Double;
      Cdecl; external 'root.so' name '__swap_double';

    Function B_Host_To_BEndian_Float( Arg: Float ): Float;
      Cdecl; external 'root.so' name '__swap_float';

    Function B_Host_To_BEndian_Int64( Arg: Int64 ): Int64;
      Cdecl; external 'root.so' name '__swap_int64';

    Function B_Host_To_BEndian_Int32( Arg: Int32 ): Int32;
      Cdecl; external 'root.so' name '__swap_int32';

    Function B_Host_To_BEndian_Int16( Arg: Int16 ): Int16;
      CDecl; external 'root.so' name '__swap_int16';

   { Little -> Host Native }

    Function B_LEndian_To_Host_Double( Arg: Double ): Double;

    Function B_LEndian_To_Host_Float( Arg: Float ): Float;

    Function B_LEndian_To_Host_Int64( Arg: Int64 ): Int64;

    Function B_LEndian_To_Host_Int32( Arg: Int32 ): Int32;

    Function B_LEndian_To_Host_Int16( Arg: Int16 ): Int16;

   { Big -> Host Native }

    Function B_BEndian_To_Host_Double( Arg: Double ): Double;
      Cdecl; external 'root.so' name '__swap_double';

    Function B_BEndian_To_Host_Float( Arg: Float ): Float;
      Cdecl; external 'root.so' name '__swap_float';

    Function B_BEndian_To_Host_Int64( Arg: Int64 ): Int64;
      Cdecl; external 'root.so' name '__swap_int64';

    Function B_BEndian_To_Host_Int32( Arg: Int32 ): Int32;
      Cdecl; external 'root.so' name '__swap_int32';

    Function B_BEndian_To_Host_Int16( Arg: Int16 ): Int16;
      CDecl; external 'root.so' name '__swap_int16';

   {$Else}

   { Host is Big }
    Const
      B_Host_Is_LEndian = False; {0}
      B_Host_Is_BEndian = True; {1}

   { Host Native -> Little }
    Function B_Host_To_LEndian_Double( Arg: Double ): Double;
      Cdecl; external 'root.so' name '__swap_double';

    Function B_Host_To_LEndian_Float( Arg: Float ): Float;
      Cdecl; external 'root.so' name '__swap_float';

    Function B_Host_To_LEndian_Int64( Arg: Int64 ): Int64;
      Cdecl; external 'root.so' name '__swap_int64';

    Function B_Host_To_LEndian_Int32( Arg: Int32 ): UInt32;
      Cdecl; external 'root.so' name '__swap_int32';

    Function B_Host_To_LEndian_Int16( Arg: Int16 ): UInt16;
      CDecl; external 'root.so' name '__swap_int16';

   { Host Native -> Big }

    Function B_Host_To_BEndian_Double( Arg: Double ): Double;

    Function B_Host_To_BEndian_Float( Arg: Float ): Float;

    Function B_Host_To_BEndian_Int64( Arg: Int64 ): Int64;

    Function B_Host_To_BEndian_Int32( Arg: Int32 ): Int32;

    Function B_Host_To_BEndian_Int16( Arg: Int16 ): Int16;

   { Little -> Host Native }

    Function B_LEndian_To_Host_Double( Arg: Double ): Double;
      Cdecl; external 'root.so' name '__swap_double';

    Function B_LEndian_To_Host_Float( Arg: Float ): Float;
      Cdecl; external 'root.so' name '__swap_float';

    Function B_LEndian_To_Host_Int64( Arg: Int64 ): Int64;
      Cdecl; external 'root.so' name '__swap_int64';

    Function B_LEndian_To_Host_Int32( Arg: Int32 ): Int32;
      Cdecl; external 'root.so' name '__swap_int32';

    Function B_LEndian_To_Host_Int16( Arg: Int16 ): Int16;
      CDecl; external 'root.so' name '__swap_int16';

   { Big -> Host Native }

    Function B_BEndian_To_Host_Double( Arg: Double ): Double;

    Function B_BEndian_To_Host_Float( Arg: Float ): Float;

    Function B_BEndian_To_Host_Int64( Arg: Int64 ): Int64;

    Function B_BEndian_To_Host_Int32( Arg: Int32 ): Int32;

    Function B_BEndian_To_Host_Int16( Arg: Int16 ): Int16;

   {$EndIf}

   { Just-do-it macros }

    Function B_Swap_Double( Arg: Double ): Double;
      Cdecl; external 'root.so' name '__swap_double';

    Function B_Swap_Float( Arg: Float ): Float;
      Cdecl; external 'root.so' name '__swap_float';

    Function B_Swap_Int64( UArg: Int64 ): Int64;
      Cdecl; external 'root.so' name '__swap_int64';

    Function B_Swap_Int32( UArg: UInt32 ): UInt32;
      Cdecl; external 'root.so' name '__swap_int32';

    Function B_Swap_Int16( UArg: UInt16 ): UInt16;
      CDecl; external 'root.so' name '__swap_int16';

   { Berkeley macros }

    { #define htonl(x) B_HOST_TO_BENDIAN_INT32(x) }
    { #define ntohl(x) B_BENDIAN_TO_HOST_INT32(x) }
    { #define htons(x) B_HOST_TO_BENDIAN_INT16(x) }
    { #define ntohs(x) B_BENDIAN_TO_HOST_INT16(x) }

{-------------------------------------------}
{ Messenger.h - Copyright 1995-1998, Be Inc }
{-------------------------------------------}

    { _IMPEXP_BE bool operator<(const BMessenger & a, const BMessenger & b); }
    { _IMPEXP_BE bool operator!=(const BMessenger & a, const BMessenger & b); }

    Type
      BMessenger = Class
                    public
                     Constructor BMessenger;
                     Constructor BMessenger( Mime_Sig: PChar; Team: Team_Id; {=-1} Var PErr: Status_T {=null} );
                     Constructor BMessenger( Const Handler: BHandler; Const Looper: BLooper; {=null} Var PErr: Status_T {=null} );
                     Constructor BMessenger( Const from: BMessenger );
                     Destructor finishBMessenger;
                    { target }
                     Function IsTargetLocal: bool; {const}
                     Function Target( Var Looper: PBLooper ): PBHandler; {const}
                     Function LockTarget: Bool; {const}
                     Function LockTargetWithTimeout( TimeOut: BigTime_T ): Status_T; {const}
                    { Message sending }
                     Function SendMessage( Command: UInt32; Var Reply_To: BHandler {=null} ): Status_T; {const}
                     Function SendMessage( Var A_Message: BMessage; Var Reply_To: BHandler; {=null} TimeOut: BigTime_T {=B_Infinite_Timeout} ): Status_T; {const}
                     Function SendMessage( Var A_Message: BMessage; Reply_To: BMessenger; TimeOut: BigTime_T {=B_Infinite_TimeOut} ): Status_T; {const}
                     Function SendMessage( Command: UInt32; Var Reply: BMessage ): Status_T; {const}
                     Function SendMessage( Var A_Message, Reply: BMessage; Send_Timeout {=B_Infinite_Timeout}, Reply_Timeout: BigTime_T {=B_Infinite_Timeout} ): Status_T; {const}
                    { Operators and misc }
                    { BMessenger &operator=(const BMessenger &from) }
                    { bool operator==(const BMessenger &other) const }
                     Function IsValid: Bool; {const}
                     Function Team: Team_Id; {const}
                    { Private or reserved }
                    private
                    { friend class BRoster }
                    { friend class _TRoster_ }
                    { friend class BMessage }
                    { friend inline void _set_message_reply_(BMessage *, BMessenger) }
                    { friend status_t swap_data(type_code, void *, size_t, swap_action) }
                    { friend bool operator<(const BMessenger & a, const BMessenger & b) }
                    { friend bool operator!=(const BMessenger & a, const BMessenger & b) }
                     Constructor BMessenger( NewTeam: Team_Id; Port: Port_Id; Token: Int32; Preferred: Bool );
                     Procedure InitData( Mime_Sig: PChar; NewTeam: Team_Id; Var PErr: Status_T );
                    private
                     fPort: Port_Id;
                     fHandlerToken: Int32;
                     fTeam: Team_Id;
                     Extra0: Int32;
                     Extra1: Int32;
                     fPreferredTarget: Bool;
                     Extra2,
                     Extra3,
                     Extra4: Bool;
                   End;

{-----------------------------------------}
{ Invoker.h - Copyright 1995-1998, Be Inc }
{-----------------------------------------}

    Type
      BInvoker = Class
                  public
                   Constructor BInvoker;
                   Constructor BInvoker( Var Message: BMessage; Const Handler: BHandler; Const Looper: BLooper {=null} );
                   Constructor BInvoker( Var Message: BMessage; Target: BMessenger );
                   Destructor finishBInvoker; virtual;
                   Function SetMessage( Var Message: BMessage ): Status_T; virtual;
                   Function Message: PBMessage; {const}
                   Function Command: UInt32; {const}
                   Function SetTarget( Const H: BHandler; Const Loop: BLooper {=null} ): Status_T; virtual;
                   Function SetTarget( Messenger: BMessenger ): Status_T; virtual;
                   Function IsTargetLocal: Bool; {const}
                   Function Target( Var Looper: PBLooper {=null} ): PBHandler; {const}
                   Function Messenger: BMessenger; {const}
                   Function SetHandlerForReply( Var Handler: BHandler ): Status_T; virtual;
                   Function HandlerForReply: PBHandler; {const}
                   Function Invoke( Var Msg: BMessage {=null} ): Status_T; virtual;
                  { Invoke with BHandler notification.  Use this to perform an
                    Invoke() with some other kind of notification change code.
                    (A raw invoke should always notify as B_Control_INVOKED.)
                    Unlike a raw Invoke(), there is no standard message that is
                    sent.  If 'msg' is NULL, then nothing will be sent to this
                    invoker's target...  however, a notification message will
                    still be sent to any watchers of the invoker's handler.
                    Note that the BInvoker class does not actually implement
                    any of this behavior -- it is up to subclasses to override
                    Invoke() and call Notify() with the appropriate change code. }
                   Function InvokeNotify( Var Msg: BMessage; Kind: UInt32 {=B_Control_Invoked} ): Status_T;
                   Function SetTimeout( Timeout: BigTime_T ): Status_T;
                   Function Timeout: BigTime_T; {const}
                  protected
                  { Return the change code for a notification.  This is either
                    B_Control_INVOKED for raw Invoke() calls, or the kind
                    supplied to InvokeNotify().  In addition, 'notify' will be
                    set to true if this was an InvokeNotify() call, else false. }
                   Function InvokeKind( Var Notify: Bool {=null} ): UInt32;
                  { Start and end an InvokeNotify context around an Invoke() call.
                    These are only needed for writing custom methods that
                    emulate the standard InvokeNotify() call. }
                   Procedure BeginInvokeNotify( Kind: UInt32 {=B_Control_Invoked} );
                   Procedure EndInvokeNotify;
                  private
                   Procedure _ReservedInvoker1; virtual;
                   Procedure _ReservedInvoker2; virtual;
                   Procedure _ReservedInvoker3; virtual;
                   Constructor BInvoker( Const Data: BInvoker );
                  { BInvoker &operator=(const BInvoker &) }
                  private
                   fMessage: PBMessage;
                   fMessenger: BMessenger;
                   fReplyTo: PBHandler;
                   fTimeout,
                   fNotifyKind: Int32;
                   _Reserved_BInvoker: packed array [ 1 .. 2 ] of UInt32;
                 End;

{--------------------------------------}
{ Font.h - Copyright 1997-1998, Be Inc }
{--------------------------------------}

    Const
      B_Font_Family_Length = 63;
      B_Font_Style_Length = 63;
     {enum}
      B_Char_Spacing = 0;
      B_String_Spacing = 1;
      B_Bitmap_Spacing = 2;
      B_Fixed_Spacing = 3;
     {enum Font_Direction}
      B_Font_Left_To_Right = 0;
      B_Font_Right_To_Left = 1;
     {enum}
      B_Disable_AntiAliasing = $1;
      B_Force_AntiAliasing = $2;
     {enum}
      B_Truncate_End = 0;
      B_Truncate_Beginning = 1;
      B_Truncate_Middle = 2;
      B_Truncate_Smart = 3;
     {enum}
      B_Unicode_UTF8 = 0;
      B_ISO_8859_1 = 1;
      B_ISO_8859_2 = 2;
      B_ISO_8859_3 = 3;
      B_ISO_8859_4 = 4;
      B_ISO_8859_5 = 5;
      B_ISO_8859_6 = 6;
      B_ISO_8859_7 = 7;
      B_ISO_8859_8 = 8;
      B_ISO_8859_9 = 9;
      B_ISO_8859_10 = 10;
      B_MacIntosh_Roman = 11;
     {enum}
      B_Screen_Font_Cache = $1;
      B_Printing_Font_Cache = $2;
      B_Default_Cache_Setting = $4;
      B_App_Cache_Setting = $8;
     {enum}
      B_Has_Tuned_Font = $1;
      B_Is_Fixed = $2;
     {enum}
      B_Italic_Face = $1;
      B_UnderScore_Face = $2;
      B_Negative_Face = $4;
      B_Outlined_Face = $8;
      B_StrikeOut_Face = $10;
      B_Bold_Face = $20;
      B_Regular_Face = $40;
     { enum font_metric_mode }
      B_Screen_Metric = 0;
      B_Printing_Metric = 1;
     { enum font_file_format }
      B_TrueType_Windows = 0;
      B_PostScript_Type1_Windows = 1;

    Type
      Font_Family = packed array [ 1.. B_Font_Family_Length + 1 ] of Char;
      Font_Style = packed array [ 1.. B_Font_Style_Length + 1 ] of Char;
      Font_Direction = LongInt;
      Font_Metric_Mode = LongInt;
      Font_File_Format = LongInt;
      Unicode_Block = Class
                       public
                        Constructor Unicode_Block; {inline}
                        Constructor Unicode_Block( Block2, Block1: Int64 ); {inline}
                        Function Includes( Const Block: Unicode_Block ): Bool; {const} {inline}
                        Function _And( Const Block: Unicode_Block ): Unicode_Block; {const} {inline}
                        Function _Or( Const Block: Unicode_Block ): Unicode_Block; {const} {inline}
                        Function Assign( Const Block: Unicode_Block ): Unicode_Block; {inline}
                        Function Equal( Const Block: Unicode_Block ): Bool; {const} {inline}
                        Function NotEqual( Const Block: Unicode_Block ): Bool; {const} {inline}
                       private
                        fData: packed array [ 1.. 2 ] of Int64;
                      End;
      Edge_Info = Record
                    Left,
                    Right: Float;
                  End;
      Font_Height = Record
                      Ascent,
                      Descent,
                      Leading: Float;
                    End;
      Escapement_Delta = Record
                           NonSpace,
                           Space: Float;
                         End;
      Font_Cache_Info = Record
                          Sheared_Font_Penalty,
                          Rotated_Font_Penalty: Int32;
                          Oversize_Threshold: Float;
                          Oversize_Penalty: Int32;
                          Cache_Size: Int32;
                          Spacing_Size_Threshold: Float;
                        End;
      Tuned_Font_Info = Record
                          Size,
                          Shear,
                          Rotation: Float;
                          Flags: UInt32;
                          Face: UInt16;
                        End;
      PStringArray = packed array [ 1 .. 100000 ] of PString;
      BStringArray = packed array [ 1 .. 100000 ] of BString;
      Int32Array = packed array [ 1 .. 100000 ] of Int32;
      FloatArray = packed array [ 1 .. 100000 ] of Float;
      CharArray = packed array [ 1 .. 100000 ] of Char;
      BPointArray = packed array [ 1 .. 100000 ] of BPoint;
      Edge_InfoArray = packed array [ 1 .. 100000 ] of Edge_Info;
      BRectArray = packed array [ 1 .. 100000 ] of BRect;
      Escapement_DeltaArray = packed array [ 1 .. 100000 ] of Escapement_Delta;
      BShapeArray = packed array [ 1 .. 100000 ] of ^BShape;
      BoolArray = packed array [ 1 .. 100000 ] of Bool;
      PBFont = ^BFont;
      BFont = Class
               public
                Constructor BFont;
                Constructor BFont2( Const Font: BFont );
                Constructor BFont3( Var Font: BFont );
                Function SetFamilyAndStyle( Const Family: Font_Family; Const Style: Font_Style ): Status_T;
                Procedure SetFamilyAndStyle( Code: UInt32 );
                Function SetFamilyAndFace( Const Family: Font_Family; Face: UInt16 ): Status_T;
                Procedure SetSize( Size: Float );
                Procedure SetShear( Shear: Float );
                Procedure SetRotation( Rotation: Float );
                Procedure SetSpacing( Spacing: UInt8 );
                Procedure SetEncoding( Encoding: UInt8 );
                Procedure SetFace( Face: UInt16 );
                Procedure SetFlags( Flags: UInt32 );
                Procedure GetFamilyAndStyle( Var Family: Font_Family; Var Style: Font_Style ); {const}
                Function FamilyAndStyle: UInt32; {const}
                Function Size: Float; {const}
                Function Shear: Float; {const}
                Function Rotation: Float; {const}
                Function Spacing: UInt8; {const}
                Function Encoding: UInt8; {const}
                Function Face: UInt16; {const}
                Function Flags: UInt32; {const}
                Function Direction: Font_Direction; {const}
                Function IsFixed: Bool; {const}
                Function IsFullAndHalfFixed: Bool; {const}
                Function BoundingBox: BRect; {const}
                Function Blocks: Unicode_Block; {const}
                Function FileFormat: Font_File_Format; {const}
                Function CountTuned: Int32; {const}
                Procedure GetTunedInfo( Index: Int32; Var Info: Tuned_Font_Info ); {const}
                Procedure TruncateString( Var In_Out: BString; Mode: UInt32; Width: Float ); {const}
                Procedure GetTruncatedStrings( Const Data: PStringArray; NumStrings: Int32; Mode: UInt32; Width: Float; Var ResultArray: BStringArray ); {const}
                Procedure GetTruncatedStrings( Const Data: PStringArray; NumStrings: Int32; Mode: UInt32; Width: Float; Var ResultArray: PStringArray ); {const}
                Function StringWidth( DString: PString ): Float; {const}
                Function StringWidth( DString: PString; Length: Int32 ): Float; {const}
                Procedure GetStringWidth( Const Data: PStringArray; Const Data2: Int32Array; NumStrings: Int32; Var WidthArray: FloatArray ); {const}
                Procedure GetEscapements( Const Data: CharArray; NumChars: Int32; Var EscapementArray: FloatArray ); {const}
                Procedure GetEscapements( Const Data: CharArray; NumChars: Int32; Var Delta: Escapement_Delta; Var EscapementArray: FloatArray ); {const}
                Procedure GetEscapements( Const Data: CharArray; NumChars: Int32; Var Delta: Escapement_Delta; Var EscapementArray: BPointArray ); {const}
                Procedure GetEscapements( Const Data: CharArray; NumChars: Int32; Var Delta: Escapement_Delta; Var EscapementArray, OffsetArray: BPointArray ); {const}
                Procedure GetEdges( Const Data: CharArray; NumBytes: Int32; Var EdgeArray: Edge_InfoArray ); {const}
                Procedure GetHeight( Var Height: Font_Height ); {const}
                Procedure GetBoundingBoxesAsGlymphs( Const Data: CharArray; NumChars: Int32; Mode: Font_Metric_Mode; Var BoundingBoxArray: BRectArray ); {const}
                Procedure GetBoundingBoxesAsString( Const Data: CharArray; NumChars: Int32; Mode: Font_Metric_Mode; Var Delta: Escapement_Delta; Var BoundingBoxArray: BRectArray ); {const}
                Procedure GetBoundingBoxesForStrings( Const Data: PStringArray; NumStrings: Int32; Mode: Font_Metric_Mode; Var Deltas: Escapement_DeltaArray; Var BoundingBoxArray: BRectArray ); {const}
                Procedure GetGlyphShapes( Const Data: CharArray; NumChars: Int32; Var GlyphShapedArray: BShapeArray ); {const}
                Procedure GetHasGlyphs( Const Data: CharArray; NumChars: Int32; Var HasArray: BoolArray ); {const}
               { BFont& operator=(const BFont &font) }
               { bool operator==(const BFont &font) const }
               { bool operator!=(const BFont &font) const }
                Procedure PrintToStream; {const}
               Private
               { friend class BApplication }
               { friend class BView }
               { friend void _font_control_(BFont*, int32, void*) }
                fFamilyID,
                fStyleId: UInt16;
                fSize,
                fShear,
                fRotation: Float;
                fSpacing,
                fEncoding: UInt8;
                fFace: UInt16;
                fFlags: UInt32;
                fHeight: Font_Height;
                fPrivateFlags: Int32;
                _Reserved_BFont: packed array [ 1 .. 2 ] of UInt32;
                Procedure SetPacked( Var Packet ); {const}
                Procedure GetTruncatedStrings64( Const Data: PStringArray; NumStrings: Int32; Mode: UInt32; Width: Float; Var ResultArray: PStringArray ); {const}
                Procedure GetTurncatedStrings64( Const Data: PStringArray; NumStrings: Int32; Mode: UInt32; Width: Float; Var ResultArray: BStringArray ); {const}
                Procedure _GetEscapements_( Const Data: CharArray; NumChars: Int32; Var Delta: Escapement_Delta; Mode: UInt8; Var Escapments: Float; Var Offsets: Float {=null} ); {const}
                Procedure _GetBoundingBoxes_( Const Data: CharArray; NumChars: Int32; Mode: Font_Metric_Mode; String_Escapement: Bool; Var Delta: Escapement_Delta; Var BoundBoxArray: BRectArray ); {const}
              End;

   { BFont related declarations }
    Var
      Be_Plain_Font: PBFont; external LinkLib name 'be_plain_font';
      Be_Bold_Font: PBFont; external LinkLib name 'be_bold_font';
      Be_Fixed_Font: PBFont; external LinkLib name 'be_fixed_font';

   { Private }
    Procedure _Font_Control_( Var Font: BFont; Cmd: Int32; Var Data );
      Cdecl; external LinkLib name '_font_control_';

   { BFont related declarations }
    Function Count_Font_Families: Int32;
      Cdecl; external LinkLib name 'count_font_families';

    Function Get_Font_Family( Index: Int32; Var Name: Font_Family; Var Flags: UInt32 {=null} ): Status_T;
      CDecl; external LinkLib name 'get_font_family';

    Function Count_Font_Styles( Name: Font_Family ): Int32;
      Cdecl; external LinkLib name 'count_font_styles';

    Function Get_Font_Style( Family: Font_Family; Index: Int32; Var Name: Font_Style; Var Flags: UInt32 {=null} ): Status_T;
      Cdecl; external LinkLib name 'get_font_style';

    Function Get_Font_Style( Family: Font_Family; Index: Int32; Var Name: Font_Style; Var Face: UInt16; Var Flags: UInt32 {=null} ): Status_T;
      Cdecl; external LinkLib name 'get_font_style';

    Function Update_Font_Families( Check_Only: Bool ): Bool;
      Cdecl; external LinkLib name 'update_font_families';

    Function Get_Font_Cache_Info( ID: UInt32; Var MSet ): Status_T;
      Cdecl; external LinkLib name 'get_font_cache_info';

    Function Set_Font_Cache_Info( ID: UInt32; Var MSet ): Status_T;
      Cdecl; external LinkLib name 'set_font_cache_info';

{----------------------------------------}
{ View.h - Copyright 1992-1998, Be Inc }
{----------------------------------------}

    Const
     {enum}
      B_Primary_Mouse_Button = $1;
      B_Secondary_Mouse_Button = $2;
      B_Tertiary_Mouse_Button = $4;
     {enum}
      B_Entered_View = 0;
      B_Inside_View = 1;
      b_Exited_View = 2;
      B_Outside_View = 3;
     {enum}
      B_Pointer_Events = 1;
      B_KeyBoard_Events = 2;
     {enum}
      B_Lock_Window_Focus = 1;
      B_Suspend_View_Focus = 2;
      B_No_Pointer_History = 4;
     {enum}
      B_Track_Whole_Rect = 0; {?unspecified} {temp}
      B_Track_Rect_Corner = Succ( B_Track_Whole_Rect );
     {enum}
      B_Font_Family_And_Style = $1;
      B_Font_Size = $2;
      B_Font_Shear = $4;
      B_Font_Rotation = $8;
      B_Font_Spacing = $10;
      B_Font_Encoding = $20;
      B_Font_Face = $40;
      B_Font_Flags = $80;
      B_Font_All = $FF;
     { constants }
      B_Full_Update_On_Resize: UInt32 = $80000000; { 31 }
      _B_Reserved1_: UInt32 = $40000000; { 30 }
      B_Will_Draw: UInt32 = $20000000; { 29 }
      B_Pulse_Needed: UInt32 = $10000000; { 28 }
      B_Navigable_Jump: UInt32 = $8000000; { 27 }
      B_Frame_Events: UInt32 = $4000000; { 26 }
      B_Navigable: UInt32 = $2000000; { 25 }
      B_SubPixel_Precise: UInt32 = $1000000; { 24 }
      B_Draw_On_Children: UInt32 = $800000; { 23 }
      B_Input_Method_Aware: UInt32 = $400000; { 23 }
      _B_Reserved7_: UInt32 = $200000; { 22 }
      _Resize_Mask_: UInt32 = 0; { redefined at runtime }
      _View_Top_: UInt32 = 1;
      _View_Left_: UInt32 = 2;
      _View_Bottom_: UInt32 = 3;
      _View_Right_: UInt32 = 4;
      _View_Center_: UInt32 = 5;
      B_Follow_None = 0;

    Var
      B_Follow_All,
      B_Follow_All_Sides,
      B_Follow_Bottom,
      B_Follow_H_Center,
      B_Follow_Left,
      B_Follow_Left_Right,
      B_Follow_Right,
      B_Follow_Top,
      B_Follow_Top_Bottom,
      B_Follow_V_Center: UInt32; { defined at runtime }

    Type
     { _Array_Data_ = Structure; } {temp}
     { _Array_Hdr_ = Structure; } {temp}
      P_Array_Data_ = Pointer; {^_Array_Data} {temp}
      P_Array_Hdr_ = Pointer; {^_Array_Hdr_} {temp}
      PBWindow = ^BWindow;
      PBRect = ^BRect;
      PBPicture = ^BPicture;
      PBScrollBar = ^BScrollBar;
      PBShelf = ^BShelf;
      BView = Class( BHandler )
               public
                Constructor BView( Frame: BRect; _Name: PString; ResizeMask, Flags: UInt32 );
                Destructor finishBView; virtual;
                Constructor BView( Var Data: BMessage );
                Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                Function Archive( Var Data: BMessage; Deep: Bool {=true} ): Status_T; virtual; {const}
                Procedure AttachedToWindow; virtual;
                Procedure AllAttached; virtual;
                Procedure DetachedFromWindow; virtual;
                Procedure AllDetached; virtual;
                Procedure MessageReceived( Var Msg: BMessage ); virtual;
                Procedure AddChild( Var Child, Before: BView {=null} );
                Function RemoveChild( Var Child: BView ): Bool;
                Function CountChildren: Int32; {const}
                Function ChildAt( Index: Int32 ): PBView; {const}
                Function NextSibling: PBView; {const}
                Function PreviousSibling: PBView; {const}
                Function RemoveSelf: Bool;
                Function Window: PBWindow; {const}
                Procedure Draw( UpdateRect: BRect ); virtual;
                Procedure MouseDown( Where: BPoint ); virtual;
                Procedure MouseUp( Where: BPoint ); virtual;
                Procedure MouseMoved( Where: BPoint; Code: UInt32; Const A_Message: BMessage ); virtual;
                Procedure WindowActivated( State: Bool ); virtual;
                Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                Procedure KeyUp( Bytes: PString; NumBytes: Int32 ); virtual;
                Procedure Pulse; virtual;
                Procedure FrameMoved( New_Position: BPoint ); virtual;
                Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                Procedure TargetedByScrollView( Var Scroll_View: BScrollView ); virtual;
                Procedure BeginRectTracking( StartRect: BRect; Style: UInt32 {=B_Track_Whole_Rect} );
                Procedure EndRectTracking;
                Procedure GetMouse( Var Location: BPoint; Var Buttons: UInt32; CheckMessageQueue: Bool {=true} );
                Procedure DragMessage( Var AMessage: BMessage; DragRect: BRect; Var Reply_To: BHandler {=null} );
                Procedure DragMessage( Var AMessage: BMessage; Var AnImage: BBitmap; Offset: BPoint; Var Replay_To: BHandler {=null} );
                Procedure DragMessage( Var AMessage: BMessage; Var AnImage: BBitmap; DragMode: Drawing_Mode; Offset: BPoint; Var Reply_To: BHandler {=null} );
                Function FindView( _Name: PString ): PBView; {const}
                Function Parent: PBView; {const}
                Function Bounds: BRect; {const}
                Function Frame: BRect; {const}
                Procedure ConvertToScreen( Pt: PBPoint ); {const}
                Function ConvertToScreen( Pt: BPoint ): BPoint; {const}
                Procedure ConvertFromScreen( Pt: PBPoint ); {const}
                Function ConvertFromScreen( Pt: BPoint ): BPoint; {const}
                Procedure ConvertToScreen( R: PBRect ); {const}
                Function ConvertToScreen( R: BRect ): BRect; {const}
                Procedure ConvertFromScreen( R: PBRect ); {const}
                Function ConvertFromScreen( R: BRect ): BRect; {const}
                Procedure ConvertToParent( Pt: PBPoint ); {const}
                Function ConvertToParent( Pt: BPoint ): BPoint; {const}
                Procedure ConvertFromParent( Pt: PBPoint ); {const}
                Function ConvertFromParent( Pt: BPoint ): BPoint; {const}
                Procedure ConvertToParent( R: PBRect ); {const}
                Function ConvertToParent( R: BRect ): BRect; {const}
                Procedure ConvertFromParent( R: PBRect ); {const}
                Function ConvertFromParent( R: BRect ): BRect; {const}
                Function LeftTop: BPoint; {const}
                Procedure GetClippingRegion( Var Region: BRegion ); {const}
                Procedure ConstrainClippingRegion( Var Region: BRegion ); virtual;
                Procedure ClipToPicture( Var Picture: BPicture; Where: BPoint; {=B_Origin} Sync: Bool {=true} );
                Procedure ClipToInversePicture( Var Picture: BPicture; Where: BPoint; {=B_Origin} Sync: Bool {=true} );
                Procedure SetDrawingMode( Mode: Drawing_Mode ); virtual;
                Function DrawingMode: Drawing_Mode; {const}
                Procedure SetBlendingMode( SrcAlpha: Source_Alpha; AlphaFunc: Alpha_Function );
                Procedure GetBlendingMode( Var SrcAlpha: Source_Alpha; Var AlphaFunc: Alpha_Function ); {const}
                Procedure SetPenSize( Size: Float ); virtual;
                Function PenSize: Float; {const}
                Procedure SetViewCursor( Const Cursor: BCursor; Sync: Bool {=true} );
                Procedure SetViewColor( C: RGB_Color ); virtual;
                Procedure SetViewColor( Red, Green, Blue, Alpha: {=255} UChar ); {inline}
                Function ViewColor: RGB_Color; {const}
                Procedure SetViewBitmap( Const Bitmap: BBitmap; SrcRect, DstRect: BRect; FollowFlags, {=B_Rollow_Top or BFollow_Left} Options: {=B_Tile_Bitmap} UInt32 );
                Procedure SetViewBitmap( Const Bitmap: BBitmap; FollowFlags, {=B_Follow_Top or B_Follow_Left} Options: {=B_Tile_Bitmap} UInt32 );
                Procedure ClearViewBitmap;
                Function SetViewOverlay( Const Overlay: BBitmap; SrcRect, DstRect: BRect; Var ColorKey: RGB_Color; FollowFlags, {=B_Follow_Top or B_Follow_Left} Options: {=0} UInt32 ): Status_T;
                Function SetViewOverlay( Const Overlay: BBitmap; Var ColorKey: RGB_Color; FollowFlags, {=B_Follow_Top or B_Follow_Left} Options: {=0} UInt32 ): Status_T;
                Procedure ClearViewOverlay;
                Procedure SetHighColor( A_Color: RGB_Color ); virtual;
                Procedure SetHighColor( Red, Green, Blue, Alpha: {=255} UChar ); {inline}
                Function HighColor: RGB_Color; {const}
                Procedure SetLowColor( A_Color: RGB_Color ); virtual;
                Procedure SetLowColor( Red, Green, Blue, Alpha: {=255} UChar ); {inline}
                Function LowColor: RGB_Color; {const}
                Procedure SetLineMode( LineCap: Cap_Mode; LineJoin: Join_Mode; MiterLimit: {=B_Default_Miter_Limit} Float );
                Function LineJoinMode: Join_Mode; {const}
                Function LineCapMode: Cap_Mode; {const}
                Function LineMiterLimit: Float; {const}
                Procedure SetOrigin( Pt: BPoint );
                Procedure SetOrigin( X, Y: Float );
                Function Origin: BPoint; {const}
                Procedure PushState;
                Procedure PopState;
                Procedure MovePenTo( Pt: BPoint );
                Procedure MovePenTo( X, Y: Float );
                Procedure MovePenBy( X, Y: Float );
                Function PenLocation: BPoint; {const}
                Procedure StrokeLine( ToPt: BPoint; P: Pattern {=B_Solid_High} );
                Procedure StrokeLine( Pt0, Pt1: BPoint; P: Pattern {=B_Solid_High} );
                Procedure BeginLineArray( Count: Int32 );
                Procedure AddLine( Pt0, Bp1: BPoint; Col: RGB_Color );
                Procedure EndLineArray;
                Procedure StrokePolygon( Const APolygon: BPolygon; Closed: {=true} Bool; P: {=B_Solid_High} Pattern );
                Procedure StrokePolygon( Const PtArray: BPoint; NumPts: Int32; Closed: {=true} Bool; P: {=B_Solid_High} Pattern );
                Procedure StrokePolygon( Const PtArray: BPoint; NumPts: Int32; UseBounds: BRect; Closed: {=true} Bool; P: {=B_Solid_High} Pattern );
                Procedure FillPolygon( Const APolygon: BPolygon; P: {=B_Solid_High} Pattern );
                Procedure FillPolygon( Const PtArray: BPoint; NumPts: Int32; P: {=B_Solid_High} Pattern );
                Procedure FillPolygon( Const PtArray: BPoint; NumPts: Int32; UseBounds: BRect; P: {=B_Solid_High} Pattern );
                Procedure StrokeTriangle( Pt1, Pt2, Pt3: BPoint; UseBounds: BRect; P: {=B_Solid_High} Pattern );
                Procedure StrokeTriangle( Pt1, Pt2, Pt3: BPoint; P: {=B_Solid_High} Pattern );
                Procedure FillTriangle( Pt1, Pt2, Pt3: BPoint; P: {=B_Solid_High} Pattern );
                Procedure FillTriangle( Pt1, Pt2, Pt3: BPoint; UseBounds: BRect; P: {=B_Solid_High} Pattern );
                Procedure StrokeRect( R: BRect; P: {=B_Solid_High} Pattern );
                Procedure FillRect( R: BRect; P: {=B_Solid_High} Pattern );
                Procedure FillRegion( Var A_Region: BRegion; P: {=B_Solid_High} Pattern );
                Procedure InvertRect( R: BRect );
                Procedure StrokeRoundRect( R: BRect; XRadius, YRadius: Float; P: {=B_Solid_High} Pattern );
                Procedure FillRoundRect( R: BRect; XRadius, YRadius: Float; P: {=B_Solid_High} Pattern );
                Procedure StrokeEllipse( Center: BPoint; XRadius, YRadius: Float; P: {=B_Solid_High} Pattern );
                Procedure StrokeEllipse( R: BRect; P: {=B_Solid_High} Pattern );
                Procedure FillEllipse( Center: BPoint; XRadius, YRadius: Float; P: {=B_Solid_High} Pattern );
                Procedure FillEllipse( R: BRect; P: {=B_Solid_High} Pattern );
                Procedure StrokeArc( Center: BPoint; XRadius, YRadius, Start_Angle, Arc_Angle: Float; P: {=B_Solid_High} Pattern );
                Procedure StrokeArc( R: BRect; Start_Angle, Arc_Angle: Float; P: {=B_Solid_High} Pattern );
                Procedure FillArc( Center: BPoint; XRadius, YRadius, Start_Angle, Arc_Angle: Float; P: {=B_Solid_High} Pattern );
                Procedure FillArc( R: BRect; Start_Angle, Arc_Angle: Float; P: {=B_Solid_High} Pattern );
                Procedure StrokeBezier( Var ControlPoints: BPoint; P: {=B_Solid_High} Pattern );
                Procedure FillBezier( Var ControlPoints: BPoint; P: {=B_Solid_High} Pattern );
                Procedure StrokeShape( Var Shape: BShape; P: {=B_Solid_High} Pattern );
                Procedure FillShape( Var Shape: BShape; P: {=B_Solid_High} Pattern );
                Procedure CopyBits( Src, Dst: BRect );
                Procedure DrawBitmapAsync( Const ABitmap: BBitmap; SrcRect, DstRect: BRect );
                Procedure DrawBitmapAsync( Const ABitmap: BBitmap );
                Procedure DrawBitmapAsync( Const ABitmap: BBitmap; Where: BPoint );
                Procedure DrawBitmapAsync( Const ABitmap: BBitmap; DstRect: BRect );
                Procedure DrawBitmap( Const ABitmap: BBitmap; SrcRect, DstRect: BRect );
                Procedure DrawBitmap( Const ABitmap: BBitmap );
                Procedure DrawBitmap( Const ABitmap: BBitmap; Where: BPoint );
                Procedure DrawBitmap( Const ABitmap: BBitmap; DstRect: BRect );
                Procedure DrawChar( AChar: Char );
                Procedure DrawChar( AChar: Char; Location: BPoint );
                Procedure DrawString( AString: PString; Var Delta: {=null} Escapement_Delta );
                Procedure DrawString( AString: PString; Location: BPoint; Var Delta: {=null} Escapement_Delta );
                Procedure DrawString( AString: PString; Length: Int32; Var Delta: {=null} Escapement_Delta );
                Procedure DrawString( AString: PString; Length: Int32; Location: BPoint; Var Delta: {=null} Escapement_Delta );
                Procedure SetFont( Const Font: BFont; Mask: {=B_Font_All} UInt32 ); virtual;
               {$IfNDef _PR3_Compatible_}
                Procedure GetFont( Var Font: BFont ); {const}
               {$Else}
                Procedure GetFont( Var Font: BFont );
               {$EndIf}
                Procedure TruncateStrings( Var In_Out: BString; Mode: UInt32; Width: Float ); {const}
                Function StringWidth( Var MString: PString ): Float; {const}
                Function StringWidth( Var MString: PString; Length: Int32 ): Float; {const}
                Procedure GetStringWidths( Var Data: PStringArray; Var Data2: Int32Array; NumStrings: Int32; Var WidthArray: FloatArray ); {const}
                Procedure SetFontSize( Size: Float );
                Procedure ForceFontAliasing( Enable: Bool );
                Procedure GetFontHeight( Var Height: Font_Height ); {const}
                Procedure Invalidate( InvalRect: BRect );
                Procedure Invalidate( Const InvalRegion: BRegion );
                Procedure Invalidate;
                Procedure SetDiskMode( FileName: PString; Offset: LongInt );
                Procedure BeginPicture( Var A_Picture: BPicture );
                Procedure AppendToPicture( Var A_Picture: BPicture );
                Function EndPicture: PBPicture;
                Procedure DrawPicture( Const A_Picture: BPicture );
                Procedure DrawPicture( Const A_Picture: BPicture; Where: BPoint );
                Procedure DrawPicture( FileName: PString; Offset: LongInt; Where: BPoint );
                Procedure DrawPictureAsync( Const A_Picture: BPicture );
                Procedure DrawPictureAsync( Const A_Picture: BPicture; Where: BPoint );
                Procedure DrawPictureAsync( FileName: PString; Offset: LongInt; Where: BPoint );
                Function SetEventMask( Mask, Options: {=0} UInt32 ): Status_T;
                Function EventMask: UInt32;
                Function SetMouseEventMask( Mask, Options: {=0} UInt32 ): Status_T;
                Procedure SetFlags( Flags: UInt32 ); virtual;
                Function Flags: UInt32; {const}
                Procedure SetResizingMode( Mode: UInt32 ); virtual;
                Function ResizingMode: UInt32; {const}
                Procedure MoveBy( Dh, Dv: Float );
                Procedure MoveTo( Where: BPoint );
                Procedure MoveTo( X, Y: Float );
                Procedure ResizeBy( Dh, Dv: Float );
                Procedure ResizeTo( Width, Height: Float );
                Procedure ScrollBy( Dh, Dv: Float );
                Procedure ScrollTo( X, Y: Float ); {inline}
                Procedure ScrollTo( Where: BPoint ); virtual;
                Procedure MakeFocus( FocusState: {=true} Bool ); virtual;
                Function IsFocus: Bool; {const}
                Procedure Show; virtual;
                Procedure Hide; virtual;
                Function IsHidden: Bool; {const}
                Function IsHidden( Const Looking_From: BView ): Bool; {const}
                Procedure Flush; {const}
                Procedure Sync; {const}
                Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                Procedure ResizeToPreferred; virtual;
                Function ScrollBar( Posture: Orientation ): PBScrollBar; {const}
                Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                Function IsPrinting: Bool; {const}
                Procedure SetScale( Scale: Float ); {const}
               { reserved }
                Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                Procedure DrawAfterChildren( R: BRect ); virtual;
               private
               { friend class BScrollBar }
               { friend class BWindow }
               { friend class BBitmap }
               { friend class BPrintJob }
               { friend class BShelf }
               { friend class BTabView }
                Procedure _ReservedView2; virtual;
                Procedure _ReservedView3; virtual;
                Procedure _ReservedView4; virtual;
                Procedure _ReservedView5; virtual;
                Procedure _ReservedView6; virtual;
                Procedure _ReservedView7; virtual;
                Procedure _ReservedView8; virtual;
               {$IfNDef _PR3_Compatible_}
                Procedure _ReservedView9; virtual;
                Procedure _ReservedView10; virtual;
                Procedure _ReservedView11; virtual;
                Procedure _ReservedView12; virtual;
                Procedure _ReservedView13; virtual;
                Procedure _ReservedView14; virtual;
                Procedure _ReservedView15; virtual;
                Procedure _ReservedView16; virtual;
               {$EndIf}
                Constructor BView( Const Data: BView );
               { BView &operator=(const BView &) }
                Procedure InitData( F: BRect; NewName: PString; Rs, Fl: UInt32 );
                Function ArchiveChildren( Var Data: BMessage; Deep: Bool ): Status_T; {const}
                Function UnarchiveChildren( Var Data: BMessage; Var W: {=null} BWindow ): Status_T;
                Function SetViewImage( Const Bitmap: BBitmap; SrcRect, DstRect: BRect; FollowFlags, Options: UInt32 ): Status_T;
                Procedure BeginPicture_Pr( Var A_Picture: BPicture; R: BRect );
                Procedure SetPattern( Pat: Pattern );
                Procedure DoBezier( Gr: Int32; Var ControlPoints: BPoint; P: Pattern );
                Procedure DoShape( Gr: Int32; Var Shape: BShape; P: Pattern );
                Procedure DoPictureClip( Var Picture: BPicture; Where: BPoint; Invert, NSync: Bool );
                Function Remove_From_List( Var A_View: BView ): Bool;
                Function Remove_Self: Bool;
                Function Do_Owner_Check: Bool; {const}
                Procedure Set_Owner( Var The_Owner: BWindow );
                Procedure Do_Activate( State: Int32 );
                Procedure Check_Lock; {const}
                Procedure Check_Lock_No_Pick; {const}
                Procedure MoveSize( Code: UInt32; H, V: Int32 );
                Procedure Handle_Tick;
                Function Test_Area( Length: Int32 ): PString;
                Procedure Remove_Comm_Array;
                Function New_Comm_Array( Cnt: Int32 ): P_Array_Hdr_;
                Function RealParent: PBView; {const}
                Procedure SetScroller( Var Sb: BScrollBar );
                Procedure UnsetScroller( Var Sb: BScrollBar );
                Procedure RealScrollTo( Var Data: BPoint );
                Procedure Init_Cache;
                Procedure Set_Cached_State;
                Procedure Update_Cached_State;
                Procedure Set_Font_State( Const Font: BFont; Mask: UInt32 );
                Procedure Fetch_Font;
                Function Font_Encoding: UChar; {const}
                Function Shelf: PBShelf; {const}
                Procedure Set_Shelf( Var Data {BShelf} );
               private
                Server_Toke: Int32;
                f_Type: UInt32;
                Origin_H,
                Origin_V: Float;
                Owner: PBWindow;
                Parent2,
                Next_Sibling,
                Prev_Sibling,
                First_Child: PBView;
                fShowLevel: Int16;
                Top_Level_View,
                fNoISInteraction: Bool;
                CPicture: PBPicture;
                Comm: P_Array_Data_;
                fVerScroller,
                fHorScroller: PBScrollBar;
                f_Is_Printing,
                Attached,
                _Unused_Bool1,
                _Unused_Bool2: Bool;
                fPermanentState,
                fState: P_Array_Data_;
                fCachedBounds: BRect;
                fShelf: PBShelf;
                Pr_State: Pointer;
                fEventMask,
                fEventOptions: UInt32;
                _Reserved_BView: packed array [ 1.. 4 ] of UInt32;
               {$IfNDef _PR3_Compatible_}
                _More_Reserved: packed array [ 1..3 ] of UInt32;
               {$EndIf}
              End;

{-----------------------------------------}
{ Control.h - Copyright 1993-1998, Be Inc }
{-----------------------------------------}

    Const
      B_Control_Off = 0;
      B_Control_On = 1;

    Type
      BControl = Class( BView{, BInvoker} )
                  public
                   Constructor BControl( MyFrame: BRect; MyName, MyLabel: PString; Var MyMessage: BMessage; ResizeMask, MyFlags: UInt32 );
                   Destructor finishBControl; virtual;
                   Constructor BControl( Var Data: BMessage );
                   Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                   Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                   Procedure WindowActivated( State: Bool ); virtual;
                   Procedure AttachedToWindow; virtual;
                   Procedure MessageReceived( Var Msg: BMessage ); virtual;
                   Procedure MakeFocus( State: {=true} Bool ); virtual;
                   Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                   Procedure MouseDown( Pt: BPoint ); virtual;
                   Procedure MouseUp( Pt: BPoint ); Virtual;
                   Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                   Procedure DetachedFromWndow; virtual;
                   Procedure SetLabel( Text: PString ); virtual;
                   Function _Label: PString; {const}
                   Procedure SetValue( Value: Int32 ); virtual;
                   Function Value: Int32; {const}
                   Procedure SetEnabled( SetToOn: Bool ); virtual;
                   Function IsEnabled: Bool; {const}
                   Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                   Procedure ResizeToPreferred; virtual;
                   Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                   Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; ItsProperty: PString ): PBHandler; virtual;
                   Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                   Procedure AllAttached; virtual;
                   Procedure AllDetached; virtual;
                   Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                  protected
                   Function IsFocusChanging: Bool; {const}
                   Function IsTracking: Bool; {const}
                   Procedure SetTracking( State: Bool );
                   Procedure SetValueNoUpdate( newValue: Int32 );
                  private
                   Procedure _ReservedControl1; virtual;
                   Procedure _ReservedControl2; virtual;
                   Procedure _ReservedControl3; virtual;
                   Procedure _ReservedControl4; virtual;
                  { BControl &operator=(const BControl &) }
                   Procedure InitData( Var Data: {=null} BMessage );
                  private
                   fLabel: PChar;
                   fValue: Int32;
                   fEnabled,
                   fFocusChanging,
                   fTracking,
                   fWantsNav: Bool;
                   _Reserved_BControl: packed array [ 1.. 4 ] of UInt32;
                 End;

{----------------------------------------}
{ Button.h - Copyright 1992-1998, Be Inc }
{----------------------------------------}

    Type
      BButton = Class( BControl )
                 public
                  Constructor BButton( NewFrame: BRect; NewName, NewLabel: PString; Var NewMessage: BMessage; ResizeMask, {=B_Follow_Left or B_Follow_Top} NewFlags: UInt32 {=B_Will_Draw or B_Navigable } );
                  Destructor finishBButton; virtual;
                 { Archiving }
                  Constructor BButton( Var Data: BMessage );
                  Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                  Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                  Procedure Draw( UpdateRect: BRect ); virtual;
                  Procedure MouseDown( Where: BPoint ); virtual;
                  Procedure AttachedToWindow; virtual;
                  Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                  Procedure MakeDefault( State: Bool ); virtual;
                  Procedure SetLabel( Text: PString ); virtual;
                  Function IsDefault: Bool; {const}
                  Procedure MessageReceived( Var Msg: BMessage ); virtual;
                  Procedure WindowActivated( State: Bool ); virtual;
                  Procedure MouseUp( Pt: BPoint ); virtual;
                  Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                  Procedure DetachedFromWindow; virtual;
                  Procedure SetValue( NewValue: Int32 ); virtual;
                  Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                  Procedure ResizeToPreferred; virtual;
                  Function Invoke( Var Msg: BMessage {=null} ): Status_T; virtual;
                  Procedure FrameMoved( New_Position: BPoint ); virtual;
                  Procedure FrameResized( New_With, New_Height: Float ); virtual;
                  Procedure MakeFocus( State: Bool {=true} ); virtual;
                  Procedure AllAttached; virtual;
                  Procedure AllDetached; virtual;
                  Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                  Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                  Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                 private
                  Procedure _ReservedButton1; virtual;
                  Procedure _ReservedButton2; virtual;
                  Procedure _ReservedButton3; virtual;
                 { BButton &operator=(const BButton &) }
                  Function DrawDefault( NewBounds: BRect; Enabled: Bool ): BRect;
                  Function Execute: Status_T;
                 private
                  fCachedWidth: Float;
                  fDrawAsDefault: Bool;
                  _Reserved_BButton: packed array [ 1..3 ] of UInt32;
                End;

{----------------------------------------}
{ Cursor.h - Copyright 1992-1998, Be Inc }
{----------------------------------------}

    Type
      BCursor = Class( BArchivable )
                 public
                  Constructor BCursor( Const CursorData );
                  Constructor BCursor( Var Data: BMessage );
                  Destructor finishBCursor; virtual;
                  Function Archive( Var Into: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                  Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                 {reserved}
                  Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                 private
                  Procedure _ReservedCursor1; virtual;
                  Procedure _ReservedCursor2; virtual;
                  Procedure _ReservedCursor3; virtual;
                  Procedure _ReservedCursor4; virtual;
                 { friend class BApplication }
                 { friend class BView }
                 private
                  M_ServerToken,
                  M_NeedToFree: Int32;
                  _Reserved_BCursor: packed array [ 1 .. 6 ] of UInt32;
                End;

{-------------------------------------------}
{ dirent.h - Copyright 1992-1998, Be Inc }
{-------------------------------------------}

    Type
      Dirent_T = packed Record
                          D_Dev,
                          D_PDev: Dev_T;
                          D_Ino,
                          D_PIno: Ino_T;
                          D_RecLen: U_Short;
                          D_Name: packed array [ 1 .. 1 ] of Char;
                        End;
      Dirent = Dirent_T;
      PDir = ^Dir;
      Dir = packed Record
                     Fd: Integer;
                     Ent: Dirent;
                   End;

    Const
      MaxNamLen = Name_Max;

    Function OpenDir( DirName: PString ): PDir;
      Cdecl; external 'C' name 'opendir';

    Function ReadDir( Var Dirp: Dir ): Dirent;
      Cdecl; external 'C' name 'readdir';

    Function CloseDir( Var Dirp: Dir ): Integer;
      Cdecl; external 'C' name 'closedir';

    Procedure RewindDir( Var Dirp: Dir );
      Cdecl; external 'C' name 'rewinddir';

{-------------------------------------------}
{ EntryList.h - Copyright 1992-1998, Be Inc }
{-------------------------------------------}

    Type
      BEntryList = Class
                    public
                     Constructor BEntryList;
                    {$IfNDef _PR3_Compatible}
                     Destructor finishBEntryList; virtual;
                    {$Else}
                     Destructor finishBEntryList;
                    {$EndIf}
                     Function GetNextEntry( Var Entry: BEntry; Traverse: {=false} Bool ): Status_T; {=0} virtual;
                     Function GetNextRef( Var Ref: Entry_Ref ): Status_T; {=0} virtual;
                     Function GetNextDirents( Var Buf: Dirent; Length: Size_T; Count: {=Int_Max} Int32 ): Int32; {=0} virtual;
                     Function Rewind: Status_T; {=0} virtual;
                     Function CountEntries: Int32; {=0} virtual;
                    private
                    {$IfNDef _PR3_Compatible_}
                     Procedure _ReservedEntryList1; virtual;
                     Procedure _ReservedEntryList2; virtual;
                     Procedure _ReservedEntryList3; virtual;
                     Procedure _ReservedEntryList4; virtual;
                     Procedure _ReservedEntryList5; virtual;
                     Procedure _ReservedEntryList6; virtual;
                     Procedure _ReservedEntryList7; virtual;
                     Procedure _ReservedEntryList8; virtual;
                    {$EndIf}
                   End;

{-------------------------------------------}
{ Directory.h - Copyright 1992-1998, Be Inc }
{-------------------------------------------}

    Type
      BDirectory = Class( BNode{, BEntryList} )
                    public
                     Constructor BDirectory;
                     Constructor BDirectory( Const Entry: BEntry );
                     Constructor BDirectory( Const Ref: Entry_Ref );
                     Constructor BDirectory( Path: PString );
                     Constructor BDirectory( Var Dir: BDirectory; Path: PString );
                     Constructor BDirectory( Const Ref: Node_Ref );
                     Constructor BDirectory( Const Dir: BDirectory );
                     Destructor finishBDirectory; virtual;
                     Function SetTo( Const Ref: Entry_Ref ): Status_T;
                     Function SetTo( Const Entry: BEntry ): Status_T;
                     Function SetTo( Path: PString ): Status_T;
                     Function SetTo( Const Dir: BDirectory; Path: PString ): Status_T;
                     Function SetTo( Const Ref: Node_Ref ): Status_T;
                     Function GetEntry( Var Entry: BEntry ): Status_T; {const}
                     Function IsRootDirectory: Bool; {const}
                     Function FindEntry( Path: PString; Var Entry: BEntry; Traverse: {=false} Bool ): Status_T; {const}
                     Function Contains( Path: PString; Node_Flags: {=B_Any_Node} Int32 ): Bool; {const}
                     Function Contains( Const Entry: BEntry; Node_Flags: {=B_Any_Node} Int32 ): Bool; {const}
                     Function GetStatFor( Path: PString; Var St: Stat ): Status_T; {const}
                     Function GetNextEntry( Var Entry: BEntry; Traverse: {=false} Bool ): Status_T; virtual;
                     Function GetNextRef( Var Ref: Entry_Ref ): Status_T; virtual;
                     Function GetNextDirents( Var Buf: Dirent; Length: Size_T; Count: {=Int_Max} Int32 ): Int32; virtual;
                     Function Rewind: Status_T; virtual;
                     Function CountEntries: Int32; virtual;
                     Function CreateDirectory( Path: PString; Var Dir: BDirectory ): Status_T;
                     Function CreateFile( Path: PString; Var MyFile: BFile; FailIfExists: {=false} Bool ): Status_T;
                     Function CreateSymLink( Path, Content: PString; Var Link: BSymLink ): Status_T;
                    { BDirectory & operator=(const BDirectory &dir) }
                    private
                    { friend class BEntry }
                    { friend class BVolume }
                     Procedure _ErectorDirectory1; virtual;
                     Procedure _ErectorDirectory2; virtual;
                     Procedure _ErectorDirectory3; virtual;
                     Procedure _ErectorDirectory4; virtual;
                     Procedure _ErectorDirectory5; virtual;
                     Procedure _ErectorDirectory6; virtual;
                    private
                     _ErectorData: packed array [ 1..7 ] of UInt32;
                     Procedure Close_Fd; virtual;
                     Function Set_Fd( Fd: Integer ): Status_T;
                    private
                     fDirFd: Integer;
                   End;

    Function Create_Directory( Path: PString; Mode: Mode_T ): Status_T;
      Cdecl; external LinkLib name 'create_directory';

{--------------------------------------}
{ Menu.h - Copyright 1994-1998, Be Inc }
{--------------------------------------}

    Const
     {enum menu_layout}
      B_Items_In_Row = 0;
      B_Items_In_Column = 1;
      B_Items_In_Matrix = 2;
     {enum add_state}
      B_Initial_Add = 0; {?unspecified} {temp}
      B_Processing = Succ( B_Initial_Add );
      B_Abort = Succ( B_Processing );

    Type
      Menu_Layout = LongInt;
      Menu_Info = packed Record
                           Font_Size: Float;
                           f_Family: Font_Family;
                           f_Syle: Font_Style;
                           Background_Color: RGB_Color;
                           Separator: Int32;
                           Click_To_Open,
                           Triggers_Always_Shown: Bool;
                         End;
      Add_State = LongInt;

    Function Set_Menu_Info( Var Info: Menu_Info ): Status_T;
      Cdecl; external LinkLib name 'set_menu_info';

    Function Get_Menu_Info( Var Info: Menu_Info ): Status_T;
      Cdecl; external LinkLib name 'get_menu_info';

    Type
      PBMenuItem = ^BMenuItem;
      PBMenu = ^BMenu;
      PBMenuWindow = ^BMenuWindow;
      P_ExtraMenuData_ = ^_ExtraMenuData_;
      Menu_Tracking_Hook = Function( Var Data: BMenu; Var Data2 ): Bool;
      BMenu = Class( BView )
               public
                Constructor BMenu( _Title: PString; Layout: {=B_Items_In_Column} Menu_Layout );
                Constructor BMenu( _Title: PString; Width, Height: Float );
                Destructor finishBMenu; virtual;
                Constructor BMenu( Var Data: BMessage );
                Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                Procedure AttachedToWindow; virtual;
                Procedure DetachedFromWindow; virtual;
                Function AddItem( Var Item: BMenuItem ): Bool;
                Function AddItem( Var Item: BMenuItem; Index: Int32 ): Bool;
                Function AddItem( Var Item: BMenuItem; _Frame: BRect ): Bool;
                Function AddItem( Var Menu: BMenu ): Bool;
                Function AddItem( Var Menu: BMenu; Index: Int32 ): Bool;
                Function AddItem( Var Menu: BMenu; _Frame: BRect ): Bool;
                Function AddList( Var List: BList; Index: Int32 ): Bool;
                Function AddSeparatorItem: Bool;
                Function RemoveItem( Var Item: BMenuItem ): Bool;
                Function RemoveItem( Index: Int32 ): PBMenuItem;
                Function RemoveItems( Index: Int32; Count: Int32; Del: {=false} Bool ): Bool;
                Function RemoveItem( Var Menu: BMenu ): Bool;
                Function ItemAt( Index: Int32 ): PBMenuItem; {const}
                Function SubmenuAt( Index: Int32 ): PBMenu; {const}
                Function CountItems: Int32; {const}
                Function IndexOf( Var Item: BMenuItem ): Int32; {const}
                Function IndexOf( Var Menu: BMenu ): Int32; {const}
                Function FindItem( Command: UInt32 ): PBMenuItem; {const}
                Function FindItem( _Name: PString ): PBMenuItem; {const}
                Function SetTargetForItems( Var Target: BHandler ): Status_T; virtual;
                Function SetTargetForItems( Messenger: BMessenger ): Status_T; virtual;
                Procedure SetEnabled( State: Bool ); virtual;
                Procedure SetRadioMode( State: Bool ); virtual;
                Procedure SetTriggersEnabled( State: Bool ); virtual;
                Procedure SetMaxContentWidth( Max: Float ); virtual;
                Procedure SetLabelFromMarked( TurnOn: Bool );
                Function IsLabelFromMarked: Bool;
                Function IsEnabled: Bool; {const}
                Function IsRadioMode: Bool; {const}
                Function AreTriggersEnabled: Bool; {const}
                Function IsRedrawAfterSticky: Bool; {const}
                Function MaxContentWidth: Float; {const}
                Function FindMarked: PBMenuItem;
                Function SuperMenu: PBMenu; {const}
                Function SuperItem: PBMenuItem; {const}
                Procedure MessageReceived( Var Msg: BMessage ); virtual;
                Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                Procedure Draw( UpdateRect: BRect ); virtual;
                Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                Procedure ResizeToPreferred; virtual;
                Procedure FrameMoved( New_Position: BPoint ); virtual;
                Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                Procedure InvalidateLayout;
                Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                Procedure MakeFocus( State: {=true} Bool ); virtual;
                Procedure AllAttached; virtual;
                Procedure AllDetached; virtual;
               protected
                Constructor BMenu( _Frame: BRect; ViewName: PString; ResizeMask, _Flags: UInt32; Layout: Menu_Layout; ResizeToFit: Bool );
                Function ScreenLocation: BPoint; virtual;
                Procedure SetItemMargins( Left, Top, Right, Bottom: Float );
                Procedure GetItemMargins( Var Left, Top, Right, Bottom: Float ); {const}
                Function LayOut: Menu_Layout; {const}
                Procedure Show; virtual;
                Procedure Show( SelectFirstItem: Bool );
                Procedure Hide;
                Function Track( Start_Opened: {=false} Bool; Var Special_Rect: {=null} BRect ): PBMenuItem;
               public
                Function AddDynamicItem( S: Add_State ): Bool; virtual;
                Procedure DrawBackground( Update: BRect ); virtual;
                Procedure SetTrackingHook( Func: Menu_Tracking_Hook; State: Pointer );
               private
               { friend BWindow }
               { friend BMenuBar }
               { friend BMenuItem }
               { friend status_t _init_interface_kit_() }
               { friend status_t set_menu_info(menu_info *) }
               { friend status_t get_menu_info(menu_info *) }
                Procedure _ReservedMenu3; virtual;
                Procedure _ReservedMenu4; virtual;
                Procedure _ReservedMenu5; virtual;
                Procedure _ReservedMenu6; virtual;
               { BMenu &operator=(const BMenu &) }
                Procedure InitData( Var Data: {=null} BMessage );
                Function _Show( SelectFirstItem: {=false} Bool ): Bool;
                Procedure _Hide;
                Function _Track( Var Action: Integer; Start: {=-1} LongInt ): PBMenuItem;
                Function _AddItem( Var Item: BMenuItem; Index: Int32 ): Bool;
                Function RemoveItems( Index, Count: Int32; Var Item: BMenuItem; Del: {=false} Bool ): Bool;
                Procedure LayoutItems( Index: Int32 );
                Procedure ComputeLayout( Index: Int32; BestFit, MoveItems: Bool; Var Width, Height: Float );
                Function Bump( Current: BRect; Extent: BPoint; Index: Int32 ): BRect; {const}
                Function ItemLocInRect( _Frame: BRect ): BPoint; {const}
                Function CalcFrame( Where: BPoint; Var ScrollOn: Bool ): BRect;
                Function ScrollMenu( _Bounds: BRect; Loc: BPoint; Var Fast: Bool ): Bool;
                Procedure ScrollIntoView( Var Item: BMenuItem );
                Procedure DrawItems( UpdateRect: BRect );
                Function State( Var Item: {=null} PBMenuItem ): Integer; {const}
                Procedure InvokeItem( Var Item: BMenuItem; Now: {=false} Bool );
                Function OverSuper( Loc: BPoint ): Bool;
                Function OverSubMenu( Var Item: BMenuItem; Loc: BPoint ): Bool;
                Function MenuWindow: PBMenuWindow;
                Procedure DeleteMenuWindow;
                Function HitTestItems( Where, Slop: {=B_Origin} BPoint ): PBMenuItem; {const}
                Function Superbounds: BRect; {const}
                Procedure CacheFontInfo;
                Procedure ItemMarked( Var Item: BMenuItem );
                Procedure Install( Var Target: BWindow );
                Procedure Uninstall;
                Procedure SelectItem( Var M: BMenuItem; ShowSubMenu: {=0} UInt32; SelectFirstItem: {=false} Bool );
                Function CurrentSelection: PBMenuItem; {const}
                Function SelectNextItem( Var Item: BMenuItem; _Forward: Bool ): Bool;
                Function NextItem( Var Item: BMenuItem; _Forward: Bool ): PBMenuItem; {const}
                Function IsItemVisible( Var Item: BMenuItem ): Bool; {const}
                Procedure SetIgnoreHidden( _On: Bool );
                Procedure SetStickyMode( _On: Bool );
                Function IsStickyMode: Bool; {const}
                Procedure CalcTriggers;
                Function ChooseTrigger( Title: PString; Var Chars: BList ): PString;
                Procedure UpdateWindowViewSize( UpWind: {=true} Bool );
                Function IsStickyPrefOn: Bool;
                Procedure RedrawAfterSticky( _Bounds: BRect );
                Function OkToProceed( Var Data: BMenuItem ): Bool;
                Function ParseMsg( Var Msg: BMessage; Var SIndex: Int32; Var Spec: BMessage; Var Form: Int32; Var Prop: PString; Var TMenu: PBMenu; Var TItem: PBMenuItem; Var User_Data: Int32; var Reply: BMessage ): Status_T;
                Function DoMenuMsg( Var Next: PBMenuItem; Var Tar: BMenu; Var M, R, Spec: BMessage; F: Int32 ): Status_T; {const}
                Function DoMenuItemMsg( Var Next: PBMenuItem; Var Tar: BMenu; Var M, R, Spec: BMessage; F: Int32 ): Status_T; {const}
                Function DoEnabledMsg( Var Ti: BMenuItem; Var Tm: BMenu; Var M, R: BMessage ): Status_T; {const}
                Function DoLabelMsg( Var Ti: BMenuItem; Var Tm: BMenu; Var M, R: BMessage ): Status_T; {const}
                Function DoMarkMsg( Var Ti: BMenuItem; Var Tm: BMenu; Var M, R: BMessage ): Status_T; {const}
                Function DoDeleteMsg( Var Ti: BMenuItem; Var Tm: BMenu; Var M, R: BMessage ): Status_T; {const}
                Function DoCreateMsg( Var Ti: BMenuItem; Var Tm: BMenu; Var M, R: BMessage; Menu: Bool ): Status_T; {const}
               private
                sMenuInfo: Menu_Info; {static}
                sSwapped: Bool; {static}
                fChosenItem: PBMenuItem;
                fItems: BList;
                fPad: BRect;
                fSelected: PBMenuItem;
                fCachedMenuWindow: PBMenuWindow;
                fSuper: PBMenu;
                fSuperItem: PBMenuItem;
                fSuperBounds: BRect;
                fAscent,
                fDescent,
                fFontHeight: Float;
                fState2: UInt32; {duplicate}
                fLayout: Menu_Layout;
                fExtraRect: PBRect;
                fMaxContentWidth: Float;
                fInitMatrixSize: PBPoint;
                fExtraMenuData: P_ExtraMenuData_;
                _Reserved_BMenu: packed array [ 1 .. 2 ]of UInt32;
                fTrigger: Char;
                fResizeToFit,
                fUseCachedMenuLayout,
                fEnabled,
                fDynamicName,
                fRadioMode,
                fTrackNewBounds,
                fStickyMode,
                fIgnoreHidden,
                fTriggerEnabled,
                fRedrawAfterSticky,
                fAttachAborted: Bool;
              End;

{-----------------------------------------}
{ Menubar.h - Copyright 1994-1998, Be Inc }
{-----------------------------------------}

    Const
     { enum menu_bar_border }
      B_Border_Frame = 0; {?unspecified} {temp}
      B_Border_Contents = Succ( B_Border_Frame );
      B_Border_Each_Item = Succ( B_Border_Contents );

    Type
      Menu_Bar_Border = LongInt;
      BMenuBar = Class( BMenu )
                  public
                   Constructor BMenuBar( _Frame: BRect; _Title: PString; ResizeMask:{=B_Follow_Left_Right or B_Follow_Top} UInt32; _LayOut: {=B_Items_In_Row} Menu_Layout; ResizeToFit: {=true} Bool );
                   Constructor BMenuBar( Var Data: BMessage );
                   Destructor finishBMenuBar; virtual;
                   Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                   Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; {const}
                   Procedure SetBorder( Border: Menu_Bar_Border ); virtual;
                   Function Border: Menu_Bar_Border; {const}
                   Procedure Draw( UpdateRect: BRect ); virtual;
                   Procedure AttachedToWindow; virtual;
                   Procedure DetachedFromwindow; virtual;
                   Procedure MessageReceived( Var Msg: BMessage ); virtual;
                   Procedure MouseDown( Where: BPoint ); virtual;
                   Procedure WindowActivated( _State: Bool ); virtual;
                   Procedure MouseUp( Where: BPoint ); virtual;
                   Procedure FrameMoved( New_Position: BPoint ); virtual;
                   Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                   Procedure Show; virtual;
                   Procedure Hide; virtual;
                   Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                   Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                   Procedure ResizeToPreferred; virtual;
                   Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                   Procedure MakeFocus( _State: {=true} Bool );
                   Procedure AllAttached; virtual;
                   Procedure AllDetached; virtual;
                  {reserved}
                   Function Perform( D: Perform_Code; var Arg ): Status_T; virtual;
                  private
                  { friend BWindow }
                  { friend BMenuItem }
                  { friend BMenuField }
                  { friend BMenu }
                   Procedure _ReservedMenuBar1; virtual;
                   Procedure _ReservedMenuBar2; virtual;
                   Procedure _ReservedMenuBar3; virtual;
                   Procedure _ReservedMenuBar4; virtual;
                  { BMenuBar &operator=(const BMenuBar &) }
                   Procedure StartMenuBar( MenuIndex: Int32; Sticky, {=True} Show_Menu: {=false} Bool; Var Special_Rect: {=null} BRect );
                   Function TractTask( Var Arg ): LongInt; {static}
                   Function Track( Var Action: Int32; StartIndex: {=-1} Int32; ShowMenu: {=false} Bool ): PBMenuItem;
                   Procedure StealFocus;
                   Procedure RestoreFocus;
                   Procedure InitData( _Layout: Menu_Layout );
                  private
                   fBorder: Menu_Bar_Border;
                   fTrackingPID: Thread_Id;
                   fPrevFocusToken: Int32;
                   fMenuSem: Sem_Id;
                   fLastBounds: PBRect;
                   _Reserved_BMenuBar: packed array [ 1 .. 2 ] of UInt32;
                   fTracking: Bool;
                 End;

{--------------------------------------}
{ Path.h - Copyright 1992-1998, Be Inc }
{--------------------------------------}

    Type
      BPath = Class( BFlattenable )
               public
                Constructor BPath;
                Constructor BPath( Dir, Leaf: {=null} PString; Normalize: {=false} Bool );
                Constructor BPath( Const Dir: BDirectory; Leaf: String; Nomalize: {=false} Bool );
                Constructor BPath( Const Path: BPath );
                Constructor BPath( Const Entry: BEntry );
                Constructor BPath( Const Ref: Entry_Ref );
                Destructor finishBPath; virtual;
                Function InitCheck: Status_T; {const}
                Function SetTo( Path, Leaf: {=null} PString; Nomalize: {=false} Bool ): Status_T;
                Function SetTo( Const Dir: BDirectory; Path: PString; Nomalize: {=false} Bool ): Status_T;
                Function SetTo( Const Entry: BEntry ): Status_T;
                Function SetTo( Const Ref: Entry_Ref ): Status_T;
                Function Append( Path: PString; Normalize: {=false} Bool ): Status_T;
                Procedure Unset;
                Function Path: PString; {const}
                Function Leaf: PString; {const}
                Function GetParent( Var Data: BPath ): Status_T; {const}
               { bool operator==(const BPath &item) const }
               { bool operator==(const char *path) const }
               { bool operator!=(const BPath &item) const }
               { bool operator!=(const char *path) const }
               { BPath & operator=(const BPath &item) }
               { BPath & operator=(const char *path) }
                Function IsFixedSize: Bool; virtual; {const}
                Function TypeCode: Type_Code; virtual; {const}
                Function FlattenedSize: sSize_T; virtual; {const}
                Function Flatten( Var Buffer; Size: sSize_T ): Status_T; virtual; {const}
                Function AllowsTypeCode( Code: Type_Code ): Bool; virtual; {const}
                Function Unflatten( C: Type_Code; Const Buf; Size: sSize_T ): Status_T; virtual;
               private
                Procedure _WarPath1; virtual;
                Procedure _WarPath2; virtual;
                Procedure _WarPath3; virtual;
               private
                _WarData: packed array [ 1 .. 4 ] of UInt32;
                Function Clear: Status_T;
               private
                fName: PChar;
                fCStatus: Status_T;
              End;

{----------------------------------------}
{ string.h - Copyright 1992-1998, Be Inc }
{----------------------------------------}

    Const
      __Max_ErrStr = 64; { for internal use (ppc) }

    Function MemChr( Const Src; Val: Integer; Length: Size_T ): Pointer;
      Cdecl; external 'C' name 'memchr';

    Function MemCmp( Const Src1, Src2; Len: Size_T ): Integer;
      Cdecl; external 'C' name 'memcmp';

    Function MemCpy( Var Dst; Const Src; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memcpy';

    Function MemMove( Var Dst; Const Src; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memmove';

    Function MemSet( Var Dst; Val: Integer; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memset';

   {$IfDef __PowerPC__} { prototypes for some special versions of memcpy }

    Function MemCpy_c2nc( Var Dst; Const Src; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memcpy_c2nc';

    Function MemCpy_nc2c( Var Dst; Const Src; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memcpy_nc2c';

    Function MemCpy_nc2nc( Var Dst; Const Src; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memcpy_nc2nc';

    Function MemMove_nc( Var Dst; Const Src; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memmove_nc';

    Function MovSet_nc( Var Dst; Val: Integer; Len: Size_T ): Pointer;
      Cdecl; external 'C' name 'memset_nc';

   {$EndIf}

    Function StrLen( Str: PString ): Size_T;
      Cdecl; external 'C' name 'strlen';

    Function StrCpy( Dst, Src: PString ): PString;
      Cdecl; external 'C' name 'strcpy';

    Function StrnCpy( Dst, Src: PString; Len: Size_T ): PString;
      Cdecl; external 'C' name 'strncpy';

    Function StrCat( Dst, Src: PString ): PString;
      Cdecl; external 'C' name 'strcat';

    Function StrnCat( Dst, Src: PString; Len: Size_T ): PString;
      Cdecl; external 'C' name 'strncat';

    Function StrCmp( Str1, Str2: PString ): Integer;
      Cdecl; external 'C' name 'strcmp';

    Function StrnCmp( Str1, Str2: PString; Len: Size_T ): Integer;
      Cdecl; external 'C' name 'strncmp';

    Function StrColl( Str1, Str2: PString ): Integer;
      Cdecl; external 'C' name 'strcoll';

    Function StrxFrm( Str1, Str2: PString; Len: Size_T ): Size_T;
      Cdecl; external 'C' name 'strxfrm';

    Function StrChr( Str: PString; Chr: Integer ): PString;
      Cdecl; external 'C' name 'strchr';

    Function StrrChr( Str: PString; Chr: Integer ): PString;
      Cdecl; external 'C' name 'strrchr';

    Function StrpBrk( Str, _Set: PString ): PString;
      Cdecl; external 'C' name 'strpbrk';

    Function StrSpn( Str, _Set: PString ): Size_T;
      Cdecl; external 'C' name 'strspn';

    Function Strcspn( Str, _Set: PString ): Size_T;
      Cdecl; external 'C' name 'strcspn';

    Function Strtok( Str, _Set: PString ): PString;
      Cdecl; external 'C' name 'strtok';

    Function StrTok_R( Str, _Set: PString; Var Save_Ptr: PString ): PString;
      Cdecl; external 'C' name 'strtok_r';

    Function StrStr( Str, Pat: PString ): PString;
      Cdecl; external 'C' name 'strstr';

    Function StrError( ErrNum: Integer ): PString;
      Cdecl; external 'C' name 'strerror';

    Function StrSignal( Sig: Integer ): PString;
      Cdecl; external 'C' name 'strsignal';

   { prototypes for some useful but non-standard string routines }

    Function StrCaseCmp( Str1, Str2: PString ): Integer;
      Cdecl; external 'C' name 'strcasecmp';

    Function StrnCaseCmp( Str1, Str2: PString; NChars: Size_T ): Integer;
      Cdecl; external 'C' name 'strncasecmp';

    Function StrDup( Str: PString ): PString;
      Cdecl; external 'C' name 'strdup';

    Function StpCpy( Dest, Src: PString ): PString;
      Cdecl; external 'C' name 'stpcpy';

    Function StrtCopy( Dest, Src: PString; Size: Integer ): PString;
      Cdecl; external 'C' name 'strtcopy'; { terminated strncpy() }

{----------------------------------------}
{ String.h - Copyright 1992-1998, Be Inc }
{----------------------------------------}

    Type
      PBString = ^BString;
      BString = Class
                 public
                  Constructor BString;
                  Constructor BString( Data: PString );
                  Constructor BString( Data: BString );
                  Constructor BString( Data: PString; MaxLength: Int32 );
                  Destructor finishBString;
                 {Access}
                  Function _String: PString; {const} {returns null-terminated string}
                  Function Length: Int32; {const} {length of corresponding string}
                  Function CountChars: Int32; {const} {returns number of UTF8 characters in string}
                 {Assignment}
                 { BString &operator=(const BString &) }
                 { BString &operator=(const char *) }
                 { BString &operator=(char) }
                  Function SetTo( Data: PString ): PBString;
                  Function SetTo( Data: PString; _Length: Int32 ): PBString;
                  Function SetTo( Const From: BString ): PBString; { BString &SetTo(const BString &from) }
                  Function Adopt( From: BString ): PBString; {leaves <from> empty, avoiding a copy}
                  Function SetTo( Const From: BString; _Length: Int32 ): PBString;
                  Function Adopt( From: BString; _Length: Int32 ): PBString; {leaves <from> empty, avoiding a copy}
                  Function SetTo( Data: Char; Count: Int32 ): PBString;
                 {Substring copying}
                  Function CopyInto( Into: BString; FromOffset, _Length: Int32 ): PBString; {const}
                   { returns <into> ref as it's result; doesn't do anything if <into> is <this> }
                  Procedure CopyInto( Into: PString; FromOffset, _Length: Int32 ); {const}
                   { caller guarantees that <into> is large enough }
                 {Appending}
                 { BString &operator+=(const BString &) }
                 { BString &operator+=(const char *) }
                 { BString &operator+=(char) }
                  Function Append( Data: BString ): PBString;
                  Function Append( Data: PString ): PBString;
                  Function Append( Data: BString; _Length: Int32 ): PBString;
                  Function Append( Data: PString; _Length: Int32 ): PBString;
                  Function Append( Data: Char; Count: Int32 ): PBString;
                 {Prepending}
                  Function Prepend( Data: PString ): PBString;
                  Function Prepend( Data: BString ): PBString;
                  Function Prepend( Data: PString; _Length: Int32 ): PBString;
                  Function Prepend( Data: BString; _Length: Int32 ): PBString;
                  Function Prepend( Data: Char; Count: Int32 ): PBString;
                 {Inserting}
                  Function Insert( Data: PString; Pos: Int32 ): PBString;
                  Function Insert( Data: PString; _Length, Pos: Int32 ): PBString;
                  Function Insert( Data: PString; FromOffset, _Length, Pos: Int32 ): PBString;
                  Function Insert( Data: BString; Pos: Int32 ): PBString;
                  Function Insert( Data: BString; _Length, Pos: Int32 ): PBString;
                  Function Insert( Data: BString; FromOffset, _Length, Pos: Int32 ): PBString;
                  Function Insert( Data: Char; Count, Pos: Int32 ): PBString;
                 {Removing}
                  Function Truncate( NewLength: Int32; Lazy: {=true} Bool ): PBString;
                   { pass false in <lazy> to ensure freeing up the truncated memory }
                  Function Remove( From, _Length: Int32 ): PBString;
                  Function RemoveFirst( Data: BString ): PBString;
                  Function RemoveLast( Data: BString ): PBString;
                  Function RemoveAll( Data: BString ): PBString;
                  Function RemoveFirst( Data: PString ): PBString;
                  Function RemoveLast( Data: PString ): PBString;
                  Function RemoveAll( Data: PString ): PBString;
                  Function RemoveSet( SetOfCharsToRemove: PString ): PBString;
                  Function MoveInto( Into: BString; From, _Length: Int32 ): PBString;
                  Procedure MoveInto( Into: PString; From, _Length: Int32 );
                   { caller guarantees that <into> is large enough }
                 {Compare functions}
                 { bool operator<(const BString &) const }
                 { bool operator<=(const BString &) const }
                 { bool operator==(const BString &) const }
                 { bool operator>=(const BString &) const }
                 { bool operator>(const BString &) const }
                 { bool operator!=(const BString &) const }
                 { bool operator<(const char *) const }
                 { bool operator<=(const char *) const }
                 { bool operator==(const char *) const }
                 { bool operator>=(const char *) const }
                 { bool operator>(const char *) const }
                 { bool operator!=(const char *) const }
                 {strcmp-style compare functions}
                  Function Compare( Data: BString ): Integer; {const}
                  Function Compare( Data: PString ): Integer; {const}
                  Function Compare( Data: BString; N: Int32 ): Integer; {const}
                  Function Compare( Data: PString; N: Int32 ): Integer; {const}
                  Function ICompare( Data: BString ): Integer; {const}
                  Function ICompare( Data: PString ): Integer; {const}
                  Function ICompare( Data: BString; N: Int32 ): Integer; {const}
                  Function ICompare( Data: PString; N: Int32 ): Integer; {const}
                 {Searching}
                  Function FindFirst( Data: BString ): Int32; {const}
                  Function FindFirst( Data: PString ): Int32; {const}
                  Function FindFirst( Data: BString; FromOffset: Int32 ): Int32; {const}
                  Function FindFirst( Data: PString; FromOffset: Int32 ): Int32; {const}
                  Function FindFirst( Data: Char ): Int32; {const}
                  Function FindFirst( Data: Char; FromOffset: Int32 ): Int32; {const}
                  Function FindLast( Data: BString ): Int32; {const}
                  Function FindLast( Data: PString ): Int32; {const}
                  Function FindLast( Data: BString; BeforeOffset: Int32 ): Int32; {const}
                  Function FindLast( Data: PString; BeforeOffset: Int32 ): Int32; {const}
                  Function FindLast( Data: Char ): Int32; {const}
                  Function FindLast( Data: Char; BeforeOffset: Int32 ): Int32; {const}
                  Function IFindFirst( Data: BString ): Int32; {const}
                  Function IFindFirst( Data: PString ): Int32; {const}
                  Function IFindFirst( Data: BString; FromOffset: Int32 ): Int32; {const}
                  Function IFindFirst( Data: PString; FromOffset: Int32 ): Int32; {const}
                  Function IFindLast( Data: BString ): Int32; {const}
                  Function IFindLast( Data: PString ): Int32; {const}
                  Function IFindLast( Data: BString; BeforeOffset: Int32 ): Int32; {const}
                  Function IFindLast( Data: PString; BeforeOffset: Int32 ): Int32; {const}
                 {Replacing}
                  Function ReplaceFirst( ReplaceThis, WithThis: Char ): PBString;
                  Function ReplaceLast( ReplaceThis, WithThis: Char ): PBString;
                  Function ReplaceAll( ReplaceThis, WithThis: Char; FromOffset: {=0} Int32 ): PBString;
                  Function Replace( ReplaceThis, WithThis: Char; MaxReplaceCount, FromOffset: {=0} Int32 ): PBString;
                  Function ReplaceFirst( ReplaceThis, WithThis: PString ): PBString;
                  Function ReplaceLast( ReplaceThis, WithThis: PString ): PBString;
                  Function ReplaceAll( ReplaceThis, WithThis: PString; FromOffset: {=0} Int32 ): PBString;
                  Function Replace( ReplaceThis, WithThis: PString; MaxReplaceCount, FromOffset: {=0} Int32 ): PBString;
                  Function IReplaceFirst( ReplaceThis, WithThis: Char ): PBString;
                  Function IReplaceLast( ReplaceThis, WithThis: Char ): PBString;
                  Function IReplaceAll( ReplaceThis, WithThis: Char; FromOffset: {=0} Int32 ): PBString;
                  Function IReplace( ReplaceThis, WithThis: Char; MaxReplaceCount, FromOffset: {=0} Int32 ): PBString;
                  Function IReplaceFirst( ReplaceThis, WithThis: PString ): PBString;
                  Function IReplaceLast( ReplaceThis, WithThis: PString ): PBString;
                  Function IReplaceAll( ReplaceThis, WithThis: PString; FromOffset: {=0} Int32 ): PBString;
                  Function IReplace( ReplaceThis, WithThis: PString; MaxReplaceCount, FromOffset: {=0} Int32 ): PBString;
                  Function ReplaceSet( SetOfChars: PString; _With: Char ): PBString;
                  Function ReplaceSet( SetOfChars: PString; _With: PString ): PBString;
                 {Unchecked char access}
                 { char operator[](int32 index) const }
                 { char &operator[](int32 index) }
                 {Checked char access}
                  Function ByteAt( Index: Int32 ): Char; {const}
                 {Fast low-level manipulation}
                  Function LockBuffer( MaxLength: Int32 ): PString;
                   { Make room for characters to be added by C-string like manipulation.
                     Returns the equivalent of String(), <maxLength> includes space for
                     trailing zero while used as C-string, it is illegal to call other
                     BString routines that rely on data/length consistency until
                     UnlockBuffer sets things up again. }
                  Function UnlockBuffer( _Length: {=-1} Int32 ): PBString;
                   { Finish using BString as C-string, adjusting length. If no length
                     passed in, strlen of internal data is used to determine it.
                     BString is in consistent state after this. }
                 {Uppercase<->Lowercase}
                  Function ToLower: PBString;
                  Function ToUpper: PBString;
                  Function Capitalize: PBString;
                   { Converts first character to upper-case, rest to lower-case }
                  Function CapitalizeEachWord: PBString;
                   { Converts first character in each white-space-separated word to upper-case, rest to lower-case }
                 {Escaping and Deescaping}
                  Function CharacterEscape( Original, SetOfCharsToEscape: PString; EscapeWith: Char ): PBString;
                   { copies original into <this>, escaping characters
                     specified in <setOfCharsToEscape> by prepending
                     them with <escapeWith> }
                  Function CharacterEscape( SetOfCharsToEscape: PString; EscapeWith: Char ): PBString;
                   { escapes characters specified in <setOfCharsToEscape>
                     by prepending them with <escapeWith> }
                  Function CharacterDeescape( Original: PString; EscapeChar: Char ): PBString;
                   { copy <original> into the string removing the escaping characters <escapeChar> }
                  Function CharacterDeescape( EscapeChar: Char ): PBString;
                   { remove the escaping characters <escapeChar> from the string }
                 {Simple sprintf replacement calls}
                 {Slower than sprintf but type and overflow safe}
                 { BString &operator<<(const char *) }
                 { BString &operator<<(const BString &) }
                 { BString &operator<<(char) }
                 { BString &operator<<(int) }
                 { BString &operator<<(unsigned int) }
                 { BString &operator<<(uint32) }
                 { BString &operator<<(int32) }
                 { BString &operator<<(uint64) }
                 { BString &operator<<(int64) }
                 { BString &operator<<(float) }
                   { float output hardcodes %.2f style formatting }
                 private
                  Procedure _Init( Data: PString; Data2: Int32 );
                  Procedure _DoAssign( Data: PString; Data2: Int32 );
                  Procedure _DoAppend( Data: PString; Data2: Int32 );
                  Function _GrowBy( Value: Int32 ): PString;
                  Function _OpenAtBy( Value1, Value2: Int32 ): PString;
                  Function _ShringAtBy( Value1, Value2: Int32 ): PString;
                  Procedure _DoPrepend( Data: PString; Data2: Int32 );
                  Function _FindAfter( Data: PString; Value1, Value2: Int32 ): Int32; {const}
                  Function _IFindAfter( Data: PString; Value1, Value2: Int32 ): Int32; {const}
                  Function _ShortFindAfter( Data: PString; Value: Int32 ): Int32; {const}
                  Function _FindBefore( Data: PString; Value1, Value2: Int32 ): Int32; {const}
                  Function _IFindBefore( Data: PString; Value1, Value2: Int32 ): Int32; {const}
                  Procedure _SetLength( Value: Int32 );
                 {$IfDef Debug}
                  Procedure _SetUsingAsCString( _Flag: Bool );
                  Procedure _AssertNotUsingAsCString; {const}
                 {$Else}
                  Procedure _SetUsingAsCString( _Flag: Bool ) {};
                  Procedure _AssertNotUsingAsCString {const} {};
                 {$EndIf}
                 protected
                  _PrivateData: PString;
                End;

   { Comutative compare operators }

    Function OperatorLessThan( Data1: PString; Data2: BString ): Bool;

    Function OperatorLessOrEqual( Data1: PString; Data2: BString ): Bool;

    Function OperatorEqual( Data1: PString; Data2: BString ): Bool;

    Function OperatorGreaterThan( Data1: PString; Data2: BString ): Bool;

    Function OperatorGreaterOrEqual( Data1: PString; Data2: BString ): Bool;

    Function OperatorNotEqual( Data1: PString; Data2: BString ): Bool;

   { Non-member compare for sorting, etc. }

    Function Compare( Data1, Data2: PBString ): Integer;

    Function ICompare( Data1, Data2: PBString ): Integer;

    Function Comapre( Data1, Data2: BString ): Integer;

    Function ICompare( Data1, Data2: BString ): Integer;

{------------------------------------------}
{ MenuItem.h - Copyright 1994-1998, Be Inc }
{------------------------------------------}

    Type
      BMenuItem = Class( BArchivable{, BInvoker} )
                   public
                    Constructor BMenuItem( _Label: PString; Var _Message: BMessage; ShortCut: {=0} Char; Modifiers: {=0} UInt32 );
                    Constructor BMenuItem( Var Menu: BMenu; Var _Message: {=null} BMessage );
                    Constructor BMenuItem( Var Data: BMessage );
                    Destructor finishBMenuItem; virtual;
                    Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                    Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                    Procedure SetLabel( Name: PString ); virtual;
                    Procedure SetEnabled( State: Bool ); virtual;
                    Procedure SetMarked( State: Bool ); virtual;
                    Procedure SetTrigger( Ch: Char ); virtual;
                    Procedure SetShortcut( Ch: Char; Modifiers: UInt32 ); virtual;
                    Function _Label: PString; {const}
                    Function IsEnabled: Bool; {const}
                    Function IsMarked: Bool; {const}
                    Function Trigger: Char; {const}
                    Function Shortcut( Var Modifiers: {=null} UInt32 ): Char; {const}
                    Function Submenu: PBMenu; {const}
                    Function Menu: PBMenu; {const}
                    Function Frame: BRect; {const}
                   protected
                    Procedure GetContentSize( Var Width, Height: Float ); virtual;
                    Procedure TruncateLabel( Max: Float; New_Label: PString ); virtual;
                    Procedure DrawContent; virtual;
                    Procedure Draw; virtual;
                    Procedure Highlight( _On: Bool ); virtual;
                    Function IsSelected: Bool; {const}
                    Function ContentLocation: BPoint; {const}
                   private
                   { friend  BMenu }
                   { friend  BPopUpMenu }
                   { friend  BMenuBar }
                    Procedure _ReservedMenuItem1; virtual;
                    Procedure _ReservedMenuItem2; virtual;
                    Procedure _ReservedMenuItem3; virtual;
                    Procedure _ReservedMenuItem4; virtual;
                    Constructor BMenuItem( Const Data: BMenuItem );
                   { BMenuItem &operator=(const BMenuItem &) }
                    Procedure InitData;
                    Procedure InitMenuData( Var _Menu: BMenu );
                    Procedure Install( Var Window: BWindow );
                   protected
                    Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                   private
                    Procedure Uninstall;
                    Procedure SetSuper( Var Super: BMenu );
                    Procedure Select( _On: Bool );
                    Procedure DrawMarkSymbol;
                    Procedure DrawShortcutSymbol;
                    Procedure DrawSubmenuSymbol;
                    Procedure DrawControlChar( Control: PString );
                    Procedure SetSysTrigger( Ch: Char );
                   private
                    fLabel: PString;
                    fSubmenu: PBMenu;
                    fWindow: PBWindow;
                    fSuper: PBMenu;
                    fBounds: BRect;
                    fModifiers: UInt32;
                    fCachedWidth: Float;
                    fTriggerIndex: Int16;
                    FUserTrigger,
                    fSysTrigger,
                    fShortcutChar: Char;
                    fMark,
                    fEnabled,
                    fSelected: Bool;
                    _Reserved_BMenuItem: packed array [ 1 .. 4 ] of UInt32;
                  End;
      BSeparatorItem = Class( BMenuItem )
                        public
                         Constructor BSeparatorItem;
                         Constructor BSeparatorItem( Var Data: BMessage );
                         Destructor finishBSeparatorItem; virtual;
                         Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                         Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                         Procedure SetEnabled( State: Bool ); virtual;
                        protected
                         Procedure GetContentSize( Var Width, Height: Float ); virtual;
                         Procedure Draw; virtual;
                        private
                         Procedure _ReservedSeparatorItem1; virtual;
                         Procedure _ReservedSeparatorItem2; virtual;
                        { BSeparatorItem  &operator=(const BSeparatorItem &) }
                        private
                         _Reserved_BSeparatorItem: packed array [ 1..1 ] of UInt32;
                       End;

{-------------------------------------------}
{ MenuField.h - Copyright 1994-1998, Be Inc }
{-------------------------------------------}

    Type
      BMenuField = Class( BView )
                    public
                     Constructor BMenuField( _Frame: BRect; _Name, _Label: PString; Var Menu: BMenu; Resize, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw or B_Navigable} UInt32 );
                     Constructor BMenuField2( _Frame: BRect; _Name, _Label: PString; Var Menu: BMenu; Fixed_Size: Bool; Resize, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw or B_Navigable} UInt32 );
                     Constructor BMenuField3( Var Data: BMessage );
                     Destructor finishBMenuField; virtual;
                     Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                     Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                     Procedure Draw( Update: BRect ); virtual;
                     Procedure AttachedToWindow; virtual;
                     Procedure AllAttached; virtual;
                     Procedure MouseDown( Where: BPoint ); virtual;
                     Procedure KeyDown( Bytes: PChar; NumBytes: Int32 ); virtual;
                     Procedure MakeFocus( State: Bool ); virtual;
                     Procedure MessageReceived( Var Msg: BMessage ); virtual;
                     Procedure WindowActivated( State: Bool ); virtual;
                     Procedure MouseUp( Pt: BPoint ); virtual;
                     Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                     Procedure DetachedFromWindow; virtual;
                     Procedure AllDetached; virtual;
                     Procedure FrameMoved( New_Position: BPoint ); virtual;
                     Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                     Function Menu: PBMenu; {const}
                     Function MenuBar: PBMenuBar; {const}
                     Function MenuItem: PBMenuItem; {const}
                     Procedure SetLabel( _Label: PString ); virtual;
                     Function GetLabel: PString; {const}
                     Procedure SetEnabled( _On: Bool ); virtual;
                     Function IsEnabled: Bool; {const}
                     Procedure SetAlignment( _Label: Alignment ); virtual;
                     Function GetAlignment: Alignment; {const}
                     Procedure SetDivided( Dividing_Line: Float ); virtual;
                     Function Divider: Float; {const}
                     Procedure ShowPopUpMarker;
                     Procedure HidePopUpMarker;
                     Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                     Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                     Procedure ResizeToPreferred; virtual;
                     Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                    {reserved}
                     Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                    private
                    { friend class _BMCMenuBar_ }
                     Procedure _ReservedMenuField1; virtual;
                     Procedure _ReservedMenuField2; virtual;
                     Procedure _ReservedMenuField3; virtual;
                    { BMenuField &operator=(const BMenuField &) }
                     Procedure InitObject( _Label: PString );
                     Procedure InitObject2;
                     Procedure DrawLabel( _Bounds, Update: BRect );
                     Procedure InitMenu( Var _Menu: BMenu ); {static}
                     Function MenuTask( Var Arg ): LongInt; {static}
                    private
                     fLabel: PChar;
                     fMenu: PBMenu;
                     fMenuBar: PBMenuBar;
                     fAlign: Alignment;
                     fDivider,
                     fStringWidth: Float;
                     fEnabled,
                     fSelected,
                     fTransition,
                     fFixedSizeMB: Bool;
                     fMenuTaskId: Thread_Id;
                     _reserved_BMenuField: packed array [ 1 .. 3 ] of UInt32;
                   End;

{--------------------------------------}
{ File.h - Copyright 1992-1998, Be Inc }
{--------------------------------------}

    Type
      BFile = Class( BNode{, BPositionIO} )
               public
                Constructor BFile;
                Constructor BFile( Var Reg: Entry_Ref; Open_Mode: UInt32 );
                Constructor BFile( Const Entry: BEntry; Open_Mode: UInt32 );
                Constructor BFile( Path: PString; Open_Mode: UInt32 );
                Constructor BFile( Const Dir: BDirectory; Path: PString; Open_Mode: UInt32 );
                Constructor BFile( Const _File: BFile );
                Destructor finishBFile; virtual;
                Function SetTo( Const Ref: Entry_Ref; Open_Mode: UInt32 ): Status_T;
                Function SetTo( Const Entry: BEntry; Open_Mode: UInt32 ): Status_T;
                Function SetTo( Path: PString; Open_Mode: UInt32 ): Status_T;
                Function SetTo( Const Dir: BDirectory; Path: PString; Open_Mode: UInt32 ): Status_T;
                Function IsReadable: Bool; {const}
                Function IsWritable: Bool; {const}
                Function Read( Var Buffer; Size: Size_T ): sSize_T; virtual;
                Function ReadAt( Pos: Off_T; Var Buffer; Size: Size_T ): sSize_T; virtual;
                Function Write( Const Buffer; Size: Size_T ): sSize_T; virtual;
                Function WriteAt( Pos: Off_T; Const Buffer; Size: Size_T ): sSize_T; virtual;
                Function Seek( Position: Off_T; Seek_Mode: UInt32 ): Off_T; virtual;
                Function Position: Off_T; virtual; {const}
                Function SetSize( Size: Off_T ): Status_T; virtual;
               { BFile & operator=(const BFile &file) }
               private
                Procedure _PhiloFile1; virtual;
                Procedure _PhiloFile2; virtual;
                Procedure _PhiloFile3; virtual;
                Procedure _PhiloFile4; virtual;
                Procedure _PhiloFile5; virtual;
                Procedure _PhiloFile6; virtual;
               private
                _PhiloData: packed array [ 1 .. 8 ] of UInt32;
                Procedure Close_Fd; virtual;
               private
                fMode: UInt32;
              End;

{------------------------------------------}
{ MessageRunner.h - Copyright 1998, Be Inc }
{------------------------------------------}

    Type
      BMessageRunner = Class
                        public
                         Constructor BMessageRunner( Target: BMessenger; Const Msg: BMessage; Interval: BigTime_T; Count: {=-1} Int32 );
                         Constructor BMessageRunner( Target: BMessenger; Const Msg: BMessage; Interval: BigTime_T; Count: Int32; Reply_To: BMessenger );
                         Destructor finishBMessageRunner; virtual;
                         Function InitCheck: Status_T; {const}
                         Function SetInterval( Interval: BigTime_T ): Status_T;
                         Function SetCount( Count: Int32 ): Status_T;
                         Function GetInfo( Var Interval: BigTime_T; Var Count: Int32 ): Status_T; {const}
                        private
                         Procedure _ReservedMessageRunner1; virtual;
                         Procedure _ReservedMessageRunner2; virtual;
                         Procedure _ReservedMessageRunner3; virtual;
                         Procedure _ReservedMessageRunner4; virtual;
                         Procedure _ReservedMessageRunner5; virtual;
                         Procedure _ReservedMessageRunner6; virtual;
                         Constructor BMessageRunner( Const Data: BMessageRunner );
                        { BMessageRunner &operator=(const BMessageRunner &) }
                         Procedure InitData( Target: BMessenger; Const Msg: BMessage; Interval: BigTime_T; Count: Int32; Reply_To: BMessenger );
                         Function SetParams( Reset_I: Bool; Interval: BigTime_T; Reset_C: Bool; Count: Int32 ): Status_T;
                        private
                         fToken: Int32;
                         _Reserved: packed array [ 1 .. 6 ] of UInt32;
                       End;

{-----------------------------------------------}
{ MessageFilter.h - Copyright 1995-1998, Be Inc }
{-----------------------------------------------}

    Const
     {enum filter_result}
      B_Skip_Message = 0; {?unspecified} {temp}
      B_Dispatch_Message = Succ( B_Skip_Message );
     {enum message_delivery}
      B_Any_Delivery = 0; {?unspecified} {temp}
      B_Dropped_Delivery = Succ( B_Any_Delivery );
      B_Programmed_Delivery = Succ( B_Dropped_Delivery );
     {enum message_source}
      B_Any_Source = 0; {?unspecified} {temp}
      B_Remote_Source = Succ( B_Any_Source );
      B_Local_Source = Succ( B_Remote_Source );

    Type
      Filter_Result = LongInt; {enum}
      Filter_Hook = Function( Var Message: BMessage; Var Target: PBHandler; Var Filter: BMessageFilter ): Filter_Result;
      Message_Delivery = LongInt; {enum}
      Message_Source = LongInt;  {enum}
      PBMessageFilter = ^BMessageFilter;
      BMessageFilter = Class
                        public
                         Constructor BMessageFilter( What: UInt32; Func: {=null} Filter_Hook );
                         Constructor BMessageFilter( Delivery: Message_Delivery; Source: Message_Source; Func: {=null} Filter_Hook );
                         Constructor BMessageFilter( Delivery: Message_Delivery; Source: Message_Source; What: UInt32; Func: {=null} Filter_Hook );
                         Constructor BMessageFilter( Const Filter: BMessageFilter );
                         Constructor BMessageFilter( Filter: PBMessageFilter );
                         Destructor finishBMessageFilter; virtual;
                        { BMessageFilter &operator=(const BMessageFilter &from) }
                        { Hook function; ignored if filter_hook is non-NULL }
                         Function Filter( Var Message: BMessage; Var Target: PBHandler ): Filter_Result; virtual;
                         Function MessageDelivery: Message_Delivery; {const}
                         Function MessageSource: Message_Source; {const}
                         Function Command: UInt32; {const}
                         Function FiltersAnyCommand: Bool; {const}
                         Function Looper: PBLooper; {const}
                        private
                        { friend class BLooper }
                        { friend class BHandler }
                         Procedure _ReservedMessageFilter1; virtual;
                         Procedure _ReservedMessageFilter2; virtual;
                         Procedure SetLooper( Var Owner: BLooper );
                         Function FilterFunction: Filter_Hook; {const}
                        private
                         fFiltersAny: Bool;
                         What: UInt32;
                         fDelivery: Message_Delivery;
                         fSource: Message_Source;
                         fLooper: PBLooper;
                         fFilterFunction: Filter_Hook;
                         _Reserved: packed array [ 1 .. 3 ] of UInt32;
                       End;

{----------------------------------------------}
{ MessageQueue.h - Copyright 1995-1998, Be Inc }
{----------------------------------------------}

    Type
      BMessageQueue = Class
                       public
                        Constructor BMessageQueue;
                        Destructor finishBMessageQueue; virtual;
                       { Queue manipulation and query }
                        Procedure AddMessage( Var An_Event: BMessage );
                        Function RemoveMessage( Var An_Event: BMessage ): Bool;
                        Function NextMessage: PBMessage;
                        Function FindMessage( Index: Int32 ): PBMessage; {const}
                        Function FindMessage( What: UInt32; Index: {=0} Int32 ): PBMessage; {const}
                        Function CountMessages: Int32; {const}
                        Function IsEmpty: Bool; {const}
                       { Queue locking }
                        Function Lock: Bool;
                        Procedure Unlock;
                       private
                        Procedure _ReservedMessageQueue1; virtual;
                        Procedure _ReservedMessageQueue2; virtual;
                        Procedure _ReservedMessageQueue3; virtual;
                        Constructor BMessageQueue( Const Data: BMessageQueue );
                       { BMessageQueue &operator=(const BMessageQueue &) }
                        Function Message_Filter( Var An_Event: BMessage ): Char;
                        Function FindMessage( AnyWhat: Bool; What: UInt32; Index: Int32 ): PBMessage; {const}
                       private
                        The_Queue,
                        Tail: PBMessage;
                        Message_Count: Int32;
                        Locker: BLocker;
                        _reserved: packed array [ 1 .. 3 ] of UInt32;
                      End;

{---------------------------------------}
{ Shape.h - Copyright 1992-1998, Be Inc }
{---------------------------------------}

    Type
      PUInt32 = ^UInt32;
      BShapeIterator = Class
                        public
                         Constructor BShapeIterator;
                         Destructor finishBShapeInerator; virtual;
                         Function IterateMoveTo( Var Point: BPoint ): Status_T; virtual;
                         Function IterateLineTo( LineCount: Int32; Var LinePts: BPoint ): Status_T; virtual;
                         Function IterateBezierTo( BezierCount: Int32; Var BezierPts: BPoint ): Status_T; virtual;
                         Function IterateClose: Status_T; virtual;
                         Function Iterate( Var Shape: BShape ): Status_T;
                        private
                         Procedure _ReservedShapeIterator1; virtual;
                         Procedure _ReservedShapeIterator2; virtual;
                         Procedure _ReservedShapeIterator3; virtual;
                         Procedure _ReservedShapeIterator4; virtual;
                        private
                         Reserved: array [ 1 .. 4 ] of UInt32;
                       End;
      BPoint3Array = packed array [ 1 .. 3 ] of BPoint;
      BShape = Class( BArchivable )
                public
                 Constructor BShape;
                 Constructor BShape( Const CopyFrom: BShape );
                 Constructor BShape( Var Data: BMessage );
                 Destructor finishBShape; virtual;
                 Function Archive( Var Into: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                 Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                 Procedure Clear;
                 Function Bounds: BRect; {const}
                 Function AddShape( Const Other: BShape ): Status_T;
                 Function MoveTo( Point: BPoint ): Status_T;
                 Function LineTo( LinePoint: BPoint ): Status_T;
                 Function BezierTo( ControlPoints: BPoint3Array ): Status_T;
                 Function Close: Status_T;
                {reserved}
                 Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                private
                 Procedure _ReservedShape1; virtual;
                 Procedure _ReservedShape2; virtual;
                 Procedure _ReservedShape3; virtual;
                 Procedure _ReservedShape4; virtual;
                { friend BShapeIterator }
                { friend class TPicture }
                { friend BView }
                { friend class BFont }
                 Procedure GetData( Var OpCount, PtCount: Int32; Var OpList: PUInt32; Var PtList: PBPoint );
                 Procedure SetData( OpCount, PtCount: Int32; Var OpList: UInt32; Var PtList: BPoint );
                 Procedure InitData;
                private
                 fState,
                 fBuildingOp: UInt32;
                 fPrivateData: Pointer;
                 reserved_BShape: packed array [ 1 .. 4 ] of UInt32;
               End;

{------------------------------------------}
{ TextView.h - Copyright 1993-1998, Be Inc }
{------------------------------------------}

    Const
     {enum undo_state}
      B_Undo_Unavailable = 0; {?unspecified} {temp}
      B_Undo_Typing = Succ( B_Undo_Unavailable );
      B_Undo_Cut = Succ( B_Undo_Typing );
      B_Undo_Paste = Succ( B_Undo_Cut );
      B_Undo_Clear = Succ( B_Undo_Paste );
      B_Undo_Drop = Succ( B_Undo_Clear );

   {$IfDef _PR2_Compatible_}
    Procedure _ReservedTextView2_9BTextViewFv( Var _Object: BTextView; Var Drag: BMessage; Var Bitmap: PBBitmap; Var Point: BPoint; Var Handler: PBHandler );
      Cdecl; external 'C' name '_ReservedTextView2__9BTextViewFv';
   {$EndIf}

    Type
      Undo_State = LongInt; {enum}
      Text_Run = packed Record
                          Offset: Int32; {byte offset of first character of run}
                          Font: BFont; {font of run}
                          Color: RGB_Color; {color of run}
                        End;
      Text_Run_Array = packed Record
                                Count: Int32; {number of text runs}
                                Runs: packed array [ 1 .. 1 ] of Text_Run; {array of count number of runs}
                              End;
      PText_Run_Array = ^Text_Run_Array;
      BTextView = Class( BView )
                   public
                    Constructor BTextView( _Frame: BRect; _Name: PString; TextRect: BRect; ResizeMask, _Flags: {=B_Will_Draw or B_Pulse_Needed} UInt32 );
                    Constructor BTextView( _Frame: BRect; _Name: PString; TextRect: BRect; Const InitialFont: BFont; Const InitialColor: RGB_Color; ResizeMask, _Flags: UInt32 );
                    Constructor BTextView( Var Data: BMessage );
                    Destructor finishBTextView; virtual;
                    Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                    Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                    Procedure AttachedToWindow; virtual;
                    Procedure DetachedFromWindow; virtual;
                    Procedure Draw( InRect: BRect ); virtual;
                    Procedure MouseDown( Where: BPoint ); virtual;
                    Procedure MouseUp( Where: BPoint ); virtual;
                    Procedure MouseMoved( Where: BPoint; Code: UInt32; Const _Message: BMessage ); virtual;
                    Procedure WindowActivated( State: Bool ); virtual;
                    Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                    Procedure Pulse; virtual;
                    Procedure FrameResized( Width, Height: Float ); virtual;
                    Procedure MakeFocus( FocusState: {=true} Bool ); virtual;
                    Procedure MessageReceived( Var _Message: BMessage ); virtual;
                    Function ResolveSpecifier( Var _Message: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Propery: PString ): PBHandler; virtual;
                    Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                    Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                    Procedure SetText( InText: PString; Const InRuns: {=null} Text_Run_Array );
                    Procedure SetText( InText: PString; InLength: Int32; Const InRuns: {=null} Text_Run_Array );
                    Procedure SetText( Var InFile: BFile; StartOffset, InLength: Int32; Const InRuns: {=null} Text_Run_Array );
                    Procedure Insert( InText: PString; Const InRuns: {=null} Text_Run_Array );
                    Procedure Insert( InText: PString; InLength: Int32; Const InRuns: {=null} Text_Run_Array );
                    Procedure Insert( StartOffset: Int32; InText: PString; InLength: Int32; Const InRuns: {=null} Text_Run_Array );
                    Procedure Delete;
                    Procedure Delete( StartOffset, EndOffset: Int32 );
                    Function Text: PString; {const}
                    Function TextLength: Int32; {const}
                    Procedure GetText( Offset, Length: Int32; Buffer: PChar ); {const}
                    Function ByteAt( Offset: Int32 ): UChar; {const}
                    Function CountLines: Int32; {const}
                    Function CurrentLine: Int32; {const}
                    Procedure GoToLine( LineNum: Int32 );
                    Procedure Cut( Var ClipBoard: BClipBoard ); virtual;
                    Procedure Copy( Var ClipBoard: BClipBoard ); virtual;
                    Procedure Paste( Var ClipBoard: BClipBoard ); virtual;
                    Procedure Clear;
                    Function AcceptsPaste( Var ClipBoard: BClipBoard ): Bool; virtual;
                    Function AcceptsDrop( Const InMessage: BMessage ): Bool; virtual;
                    Procedure Select( StartOffset, EndOffset: Int32 ); virtual;
                    Procedure SelectAll;
                    Procedure GetSelection( Var OutStart, OutEnd: Int32 ); {const}
                    Procedure SetFontAndColor( Const InFont: BFont; InMode: {=B_Font_All} UInt32; Const InColor: {=null} RGB_Color );
                    Procedure SetFontAndColor( StartOffset, EndOffset: Int32; Const InFont: BFont; InMode: {=BFont_All} UInt32; Const InColor: {=null} RGB_Color );
                    Procedure GetFontAndColor( InOffset: Int32; Var OutFont: BFont; Var OutColor: {=null} RGB_Color ); {const}
                    Procedure GetFontAndColor( Var OutFont: BFont; Var OutMode: UInt32; Var OutColor: {=null} RGB_Color; Var OutEqColor: {=null} Bool ); {const}
                    Procedure SetRunArray( StartOffset, EndOffset: Int32; Const InRuns: Text_Run_Array );
                    Function RunArray( StartOffset, EndOffset: Int32; Var OutSize: {=null} Int32 ): PText_Run_Array; {const}
                    Function LineAt( Offset: Int32 ): Int32; {const}
                    Function LineAt( Point: BPoint ): Int32; {const}
                    Function PointAt( InOffset: Int32; Var OutHeight: {=null} Float ): BPoint; {const}
                    Function OffsetAt( Point: BPoint ): Int32; {const}
                    Function OffsetAt( Line: Int32 ): Int32; {const}
                    Procedure FindWord( InOffset: Int32; Var OutFromOffset, OutToOffset: Int32 ); virtual;
                    Function CanEndLine( Offset: Int32 ): Bool; virtual;
                    Function LineWidth( LineNum: {=0} Int32 ): Float; {const}
                    Function LineHeight( LineNum: {=0} Int32 ): Float; {const}
                    Function TextHeight( StartLinge, EndLine: Int32 ): Float; {const}
                    Procedure GetTextRegion( StartOffset, EndOffset: Int32; Var OutRegion: BRegion ); {const}
                    Procedure ScrollToOffset( InOffset: Int32 ); virtual;
                    Procedure ScrollToSelection;
                    Procedure HighLight( StartOffset, EndOffset: Int32 );
                    Procedure SetTextRect( Rect: BRect );
                    Function TextRect: BRect; {const}
                    Procedure SetStylable( Stylable: Bool );
                    Function IsStylable: Bool; {const}
                    Procedure SetTabWindow( Width: Float );
                    Function TabWidth: Float; {const}
                    Procedure MakeSelectable( Selectable: {=true} Bool );
                    Function IsSelectable: Bool; {const}
                    Procedure MakeEditable( Editable: {=true} Bool );
                    Function IsEditable: Bool; {const}
                    Procedure SetWordWrap( Wrap: Bool );
                    Function DoesWordWrap: Bool; {const}
                    Procedure SetMaxBytes( Max: Int32 );
                    Function MaxBytes: Int32; {const}
                    Procedure DisallowChar( AChar: UInt32 );
                    Procedure AllowChar( AChar: UInt32 );
                    Procedure SetAlignment( Flag: Alignment );
                    Function GetAlignment: Alignment; {const}
                    Procedure SetAutoIndex( State: Bool );
                    Function DoesAutoIndex: Bool; {const}
                    Procedure SetColorSpace( Colors: Color_Space );
                    Function ColorSpace: Color_Space; {const}
                    Procedure MakeResizable( Resize: Bool; Var ResizeView: {=null} BView );
                    Function IsResizable: Bool; {const}
                    Procedure SetDoesUndo( Undo: Bool );
                    Function DoesUndo: Bool; {const}
                    Procedure HideTyping( Enabled: Bool );
                    Function IsTypingHidden: Bool; {const}
                    Procedure ResizeToPreferred; virtual;
                    Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                    Procedure AllAttached; virtual;
                    Procedure AllDetached; virtual;
                    Function FlattenRunArray( Const InArray: Text_Run_Array; Var OutSize: {=null} Int32 ): Pointer; {static}
                    Function UnflattenRunArray( Const Data; Var OutSize: {=null} Int32 ): PText_Run_Array; {static}
                   protected
                    Procedure InsertText( InText: PString; InLength, InOffset: Int32; Const InRuns: Text_Run_Array ); virtual;
                    Procedure DeleteText( FromOffset, ToOffset: Int32 ); virtual;
                   public
                    Procedure Undo( Var Clipboard: BClipboard ); virtual;
                    Function UndoState( Var IsRedo: Bool ): Undo_State; {const}
                   protected
                    Procedure GetDragParameters( Var Drag: BMessage; Var Bitmap: PBBitmap; Var Point: BPoint; Var _BHandler: PBHandler ); virtual;
                   private
                   { friend status_t _init_interface_kit_() }
                   { friend class _BTextTrackState_ }
                   {$IfDef _PR2_Compatible_}
                   { friend Procedure _ReservedTextView2_9BTextViewFv( Var _Object: BTextView; Var Drag: BMessage; Var Bitmap: PBBitmap; Var Point: BPoint; Var Handler: PBHandler ) }
                   {$EndIf}
                    Procedure _ReservedTextView3; virtual;
                    Procedure _ReservedTextView4; virtual;
                    Procedure _ReservedTextView5; virtual;
                    Procedure _ReservedTextView6; virtual;
                    Procedure _ReservedTextView7; virtual;
                    Procedure _ReservedTextView8; virtual;
                   {$IfNDef _PR3_Compatible_}
                    Procedure _ReservedTextView9; virtual;
                    Procedure _ReservedTextView10; virtual;
                    Procedure _ReservedTextView11; virtual;
                    Procedure _ReservedTextView12; virtual;
                   {$EndIf}
                    Procedure InitObject( _TextRect: BRect; Const InitialFont: BFont; Const InitialColor: RGB_Color );
                    Procedure HandleBackSpace;
                    Procedure HandleArrowKey( InArrowKey: UInt32 );
                    Procedure HandleDelete;
                    Procedure HandlePageKey( InPageKey: UInt32 );
                    Procedure HandleAlphaKey( Bytes: PChar; NumBytes: Int32 );
                    Procedure Refresh( FromOffset, ToOffset: Int32; Erase, Scroll: Bool );
                    Procedure RecalLineBreaks( Var StartLine, EndLine: Int32 );
                    Function FindLineBreak( FrontOffset: Int32; Var OutAscent, OutDescent, IOWidth: Float ): Int32;
                    Function StyledWidth( FromOffset, Length: Int32; Var OutAscent, {=null} OutDescent: {=null} Float ): Float; {const}
                    Function ActualTabWidth( Location: Float ): Float; {const}
                    Procedure DoInsertText( InText: PString; InLength, InOffset: Int32; Const InRuns: Text_Run_Array; Var OutResult: _BTextChangeResult_ );
                    Procedure DoDeleteText( FromOffset, ToOffset: Int32; Var OutResult: _BTextChangeResult_ );
                    Procedure DrawLines( StartLine, EndLine, StartOffset: {=-1} Int32; Erase: {=false} Bool );
                    Procedure DrawCaret( Offset: Int32 );
                    Procedure InvertCaret;
                    Procedure DragCaret( Offset: Int32 );
                    Procedure StopMouseTracking;
                    Function PerformMouseUp( Where: BPoint ): Bool;
                    Function PerformMouseMoved( Where: BPoint; Code: UInt32 ): Bool;
                    Procedure TrackMouse( Where: BPoint; Const _Message: BMessage; Force: {=false} bool );
                    Procedure TrackDrag( Where: BPoint );
                    Procedure InitiateDrag;
                    Function MessageDropped( Var InMessage: BMessage; Where, Offset: BPoint ): Bool;
                    Procedure UpdateScrollBars;
                    Procedure AutoResize( DoRedraw: {=true} Bool );
                    Procedure NewOffscreen( Padding: {=0.0} Float );
                    Procedure DeleteOffScreen;
                    Procedure Activate;
                    Procedure Deactivate;
                    Procedure NormalizeFont( Var Font: BFont );
                    Function CharClassification( Offset: Int32 ): UInt32; {const}
                    Function NextInitialByte( Offset: Int32 ): Int32; {const}
                    Function PreviousInitialByte( Offset: Int32 ): Int32; {const}
                    Function GetProperty( Var Specifier: BMessage; Form: Int32; _Property: PChar; Var Reply: BMessage ): Bool;
                    Function SetProperty( Var Specifier: BMessage; Form: Int32; _Property: PChar; Var Reply: BMessage ): Bool;
                    Function CountProperties( Var Specifier: BMessage; Form: Int32; _Property: PChar; Var Reply: BMessage ): Bool;
                    Procedure HandleInputMethodChanged( Var _Message: BMessage );
                    Procedure HandleInputMethodLocationRequest;
                    Procedure CancelInputMethod;
                    Procedure LockWidthBuffer; {static}
                    Procedure UnlockWidthBuffer; {static}
                   private
                    fText: ^_BTextGapBuffer_;
                    fLines: ^_BLineBuffer_;
                    fStyles: ^_BStyleBuffer_;
                    fTextRect: BRect;
                    fSelStart,
                    fSelEnd: Int32;
                    fCaretVisible: Bool;
                    fCaretTime: BigTime_T;
                    fClickOffset,
                    fClickCount: Int32;
                    fClickTime: BigTime_T;
                    fDragOffset: Int32;
                    fCursor: UInt8;
                    fActive,
                    fStylable: Bool;
                    fTabWidth: Float;
                    fSelectable,
                    fEditable,
                    fWrap: Bool;
                    fMaxBytes: Int32;
                    fDisallowedChars: PBList;
                    fAlignment: Alignment;
                    fAutoIndent: Bool;
                    fOffScreen: PBBitmap;
                    fColorSpace: Color_Space;
                    fResizable: Bool;
                    fContainerView: PBView;
                    fUndo: ^_BUndoBuffer_;
                    fInline: ^_BInlineInput_;
                    fDragRunner,
                    fClickRunner: PBMessageRunner;
                    fWhere: BPoint;
                    fTrackingMouse: ^_BTextTrackState_;
                    fTextChange: ^_BTextChangeResult_;
                    _Reserved: packed array [ 1 .. 1 ] of UInt32;
                   {$IfNDef _PR3_Compatible}
                    _More_Reserved_BTextView: packed array [ 1 .. 8 ] of UInt32;
                   {$EndIf}
                    sWidths: ^_BWidthBuffer_; {static}
                    sWidthSem: Sem_Id; {static}
                    sWidthAtom: Int32; {static}
                  End;

    Function _Init_Interface_Kit: Status_T;
      Cdecl; external 'C' name '_init_interface_kit_';

{---------------------------------------}
{ Shelf.h - Copyright 1996-1998, Be Inc }
{---------------------------------------}

    Type
      PBDataIO = ^BDataIO;
      PBEntry = ^BEntry;
      BShelf = Class( BHandler )
                public
                 Constructor BShelf( Var View: BView; Allow_Drags: {=true} Bool; Shelf_Type: {=null} PString );
                 Constructor BShelf( Const Ref: Entry_Ref; Var View: BView; Allow_Drags: {=true} Bool; Shelf_Type: {=null} PString );
                 Constructor BShelf( Var Stream: BDataIO; Var View: BView; Allow_Drags: {=true} Bool; Shelf_Type: {=null} PString );
                 Constructor BShelf( Var Data: BMessage );
                 Destructor finishBShelf; virtual;
                 Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                 Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                 Procedure MessageReceived( Var Msg: BMessage ); virtual;
                 Function Save: Status_T;
                 Procedure SetDirty( State: Bool ); virtual;
                 Function IsDirty: Bool; {const}
                 Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                 Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                 Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                 Function AllowsDragging: Bool; {const}
                 Procedure SetAllowsDragging( State: Bool );
                 Function AllowsZombies: Bool; {const}
                 Procedure SetAllowsZombies( State: Bool );
                 Function DisplaysZombies: Bool; {const}
                 Procedure SetDisplaysZombies( State: Bool );
                 Function IsTypeEnforced: Bool; {const}
                 Procedure SetTypeEnforced( State: Bool );
                 Function SetSaveLocation( Var Data_IO: BDataIO ): Status_T;
                 Function SetSaveLocation( Const Ref: Entry_Ref ): Status_T;
                 Function SaveLocation( Var Ref: Entry_Ref ): PBDataIO; {const}
                 Function AddReplicant( Var Data: BMessage; Location: BPoint ): Status_T;
                 Function DeleteReplicant( Var Replicant: BView ): Status_T;
                 Function DeleteReplicant( Var Data: BMessage ): Status_T;
                 Function DeleteReplicant( Index: Int32 ): Status_T;
                 Function CountReplicants: Int32; {const}
                 Function ReplicantAt( Index: Int32; Var View: {=null} PBView; Var UID: {=null} UInt32; Var PErr: {=null} Status_T ): PBMessage; {const}
                 Function IndexOf( Const Replicant_View: BView ): Int32; {const}
                 Function IndexOf( Const _Archive: BMessage ): Int32; {const}
                 Function IndexOf( Id: UInt32 ): Int32; {const}
                protected
                 Function CanAcceptReplicantMessage( Var Data: BMessage ): Bool; virtual; {const}
                 Function CanAcceptReplicantView( Data1: BRect; Var Data2: BView; Var Data3: BMessage ): Bool; virtual; {const}
                 Function AdjustReplicantBy( Data1: BRect; Var Data2: BMessage ): BPoint; virtual; {const}
                 Procedure ReplicantDeleted( Index: Int32; Const _Archive: BMessage; Const Replicant: BView ); virtual;
                private
                { friend class _TContainerViewFilter_ }
                { friend void _ReservedShelf1__6BShelfFv(BShelf *const, int32, const BMessage*, const BView*) }
                 Procedure _ReservedShelf2; virtual;
                 Procedure _ReservedShelf3; virtual;
                 Procedure _ReservedShelf4; virtual;
                 Procedure _ReservedShelf5; virtual;
                {$IfNDef _PR3_Compatible_}
                 Procedure _ReservedShelf6; virtual;
                 Procedure _ReservedShelf7; virtual;
                 Procedure _ReservedShelf8; virtual;
                {$EndIf}
                 Constructor BShelf( Const Data: BShelf );
                { BShelf &operator=(const BShelf &) }
                 Function _Archive( Var Data: BMessage ): Status_T; {const}
                 Procedure InitData( Var Entry: BEntry; Var Stream: BDataIO; Var View: BView; Allow_Drags: Bool );
                 Function RealAddReplicant( Var Data: BMessage; Var Loc: BPoint; UID: UInt32 ): Status_T;
                 Function GetProperty( Var Msg: BMessage; Var Reply: BMessage ): Status_T;
                private
                 fContainerView: PBView;
                 fStream: PBDataIO;
                 fEntry: PBEntry;
                 fReplicants: BList;
                 fFilter: ^_TContainerViewFilter_;
                 fGenCount: UInt32;
                 fAllowDragging,
                 fDirty,
                 fDisplayZombies,
                 fAllowZombies,
                 fTypeEnforced: Bool;
                 _Reserved_BShelf: packed array [ 1 .. 3 ] of UInt32;
                {$IfNDef _PR3_Compatible_}
                 _More_Reserved_BShelf: packed array [ 1 .. 5 ] of UInt32;
                {$EndIf}
               End;

    Procedure _ReservedShelf1__6BShelfFv( Const Data: BShelf; Data2: Int32; Const Data3: BMessage; Const Data4: BView );
      Cdecl; external 'C' name '_ReservedShelf1__6BShelfFv';

{-------------------------------------------}
{ ScrollBar.h - Copyright 1992-1998, Be Inc }
{-------------------------------------------}

    Const
      B_V_Scroll_Bar_Width = 14;
      B_H_Scroll_Bar_Height = 14;

    Type
      BScrollBar = Class( BView )
                    public
                     Constructor BScrollBar( _Frame: BRect; _Name: PString; Var Target: BView; Min, Max: Float; Direction: Orientation );
                     Constructor BScrollBar( Var Data: BMessage );
                     Destructor finishBScrollBar; virtual;
                     Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                     Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                     Procedure AttachedToWindow; virtual;
                     Procedure SetValue( Value: Float );
                     Function Value: Float; {const}
                     Procedure SetProportion( Data: Float );
                     Function Proportion: Float; {const}
                     Procedure ValueChanged( NewValue: Float ); virtual;
                     Procedure SetRange( Min, Max: Float );
                     Procedure GetRange( Var Min, Max: Float ); {const}
                     Procedure SetSteps( SmallStep, LargeStep: Float );
                     Procedure GetSteps( Var SmallStep, LargeStep: Float ); {const}
                     Procedure SetTarget( Var Target: BView );
                     Procedure SetTarget( TargetName: PString );
                     Function Target: PBView; {const}
                     Function GetOrientation: Orientation; {const}
                     Procedure MessageReceived( Var Msg: BMessage ); virtual;
                     Procedure MouseDown( Pt: BPoint ); virtual;
                     Procedure MouseUp( Pt: BPoint ); virtual;
                     Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                     Procedure DetachedFromWindow; virtual;
                     Procedure Draw( UpdateRect: BRect ); virtual;
                     Procedure FrameMoved( New_Position: BPoint ); virtual;
                     Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                     Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                     Procedure ResizeToPreferred; virtual;
                     Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                     Procedure MakeFocus( State: {=true} Bool ); virtual;
                     Procedure AllAttached; virtual;
                     Procedure AllDetached; virtual;
                     Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                    {reserved}
                     Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                    private
                    { friend class BWindow }
                    { friend class BApplication }
                     Procedure _ReservedScrollBar1; virtual;
                     Procedure _ReservedScrollBar2; virtual;
                     Procedure _ReservedScrollBar3; virtual;
                     Procedure _ReservedScrollBar4; virtual;
                    { BScrollBar &operator=(const BScrollBar &) }
                     Procedure InitObject( Min, Max: Float; O: Orientation; Var T: BView );
                    private
                     fMin,
                     fMax,
                     fSmallStep,
                     fLargeStep,
                     fValue,
                     fProportion: Float;
                     fTarget: PBView;
                     fOrientation: Orientation;
                     fTargetName: PChar;
                     _Reserved_BScrollBar: packed array [ 1 .. 4 ] of UInt32;
                   End;

{--------------------------------------------}
{ ScrollView.h - Copyright 1993-1998, Be Inc }
{--------------------------------------------}

    Type
      BScrollView = Class( BView )
                     public
                      Constructor BScrollView( _Name: PString; Var Target: BView; ResizeMask, {=B_Follow_Left or B_Follow_Top} _Flags: {=0} UInt32; Horizontal, {=false} Vertical: {=false} Bool; Border: {=B_Fancy_Border} Border_Style );
                      Constructor BScrollView( Var Data: BMessage );
                      Destructor finishBScrollView; virtual;
                      Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                      Function Archive( Var Data: BMessage; Deep: {=true} bool ): Status_T; virtual; {const}
                      Procedure Draw( UpdateRect: BRect ); virtual;
                      Procedure AttachedToWindow; virtual;
                      Function ScrollBar( Flag: Orientation ): PBScrollBar; {const}
                      Procedure SetBorder( Border: Border_Style ); virtual;
                      Function Border: Border_Style; {const}
                      Function SetBorderHighlighted( State: Bool ): Status_T; virtual;
                      Function IsBorderHighlighted: Bool; {const}
                      Procedure SetTarget( Var New_Target: BView );
                      Function Target: PBView; {const}
                      Procedure MessageReceived( Var Msg: BMessage ); virtual;
                      Procedure MouseDown( Pt: BPoint ); virtual;
                      Procedure WindowActivated( State: Bool ); virtual;
                      Procedure MouseUp( Pt: BPoint ); virtual;
                      Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                      Procedure DetachedFromWindow; virtual;
                      Procedure AllAttached; virtual;
                      Procedure AllDetached; virtual;
                      Procedure FrameMoved( New_Position: BPoint ); virtual;
                      Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                      Function ResolvedSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                      Procedure ResizeToPreferred; virtual;
                      Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                      Procedure MakeFocus( State: {=true} Bool ); virtual;
                      Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                     {reserved}
                      Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                     private
                     { friend class BView }
                      Procedure _ReservedScrollView1; virtual;
                      Procedure _ReservedScrollView2; virtual;
                      Procedure _ReservedScrollView3; virtual;
                      Procedure _ReservedScrollView4; virtual;
                     { BScrollView &operator=(const BScrollView &) }
                      Function CalcFrame( Var Data: BView; Data2, Data3: Bool; Data4: Border_Style ): BRect; {static}
                      Function ModFlags( Data: Int32; Data2: Border_Style ): Int32;
                      Procedure InitObject;
                     private
                      fTarget: PBView;
                      fHSB,
                      fVSB: PBScrollBar;
                      fBorder: Border_Style;
                      fPrevWidth,
                      fPrevHeight: UInt16;
                      _Reserved_BScrollView: packed array [ 1 .. 3 ] of UInt32;
                      fHighlighted: Bool;
                    End;

{---------------------------------}
{ Mime.h - Copyright 1998, Be Inc }
{---------------------------------}

    Const
      B_Mime_String_Type = 'MIMS';
     {enum icon_size}
      B_Large_Icon = 32;
      B_Mini_Icon = 16;
     {enum app_verb}
      B_Open = 0; {?unspecified} {temp}
      B_Meta_Mime_Changed = 'MMCH';
      B_Icon_Changed = $1;
      B_Preferred_App_Changed = $2;
      B_Attr_Info_Changed = $4;
      B_File_Extensions_Changed = $8;
      B_Short_Description_Changed = $10;
      B_Long_Description_Changed = $20;
      B_Icon_For_Type_Changed = $40;
      B_App_Hint_Changed = $80;
      B_Mime_Type_Created = $100;
      B_Mime_Type_Deleted = $200;
      B_Sniffer_Rule_Changed = $400;
      B_Everything_Changed = $FFFFFFFF;

    Type
      Icon_Size = LongInt; {enum}
      App_Verb = LongInt; {enum}

    Var
      B_App_Mime_Type: PString; external LinkLib name 'B_APP_MIME_TYPE'; {platform dependent}
      B_Per_App_Mime_Type: PString; external LinkLib name 'B_PEF_APP_MIME_TYPE'; {application/x-be-executable}
      B_Pe_App_Mime_Type: PString; external LinkLib name 'B_PE_APP_MIME_TYPE'; {application/x-vnd.be-peexecutable}
      B_Elf_App_Mime_Type: PString; external LinkLib name 'B_ELF_APP_MIME_TYPE'; {application/x-vnd.be-elfexecutable}
      B_Resource_Mime_Type: PString; external LinkLib name 'B_RESOURCE_MIME_TYPE'; {application/x-be-resource}
      B_File_Mime_Type: PString; external LinkLib name 'B_FILE_MIME_TYPE'; {application/octet-stream}

    Function Update_Mime_Info( Path: PString; Recursive, Synchronous, Force: Integer ): Integer;
      Cdecl; external LinkLib name 'update_mime_info';

    Function Create_App_Meta_Mime( Path: PString; Recursive, Synchronous, Force: Integer ): Status_T;
      Cdecl; external LinkLib name 'create_app_meta_mime';

    Function Get_Device_Icon( Dev: PString; Var Icon; Size: Int32 ): Status_T;
      Cdecl; external LinkLib name 'get_device_icon';

    Type
      PBFile = ^BFile;
      Dispatch_Function = Function( Var Data: BMessage ): Pointer;
      BMimeType = Class
                   public
                    Constructor BMimeType;
                    Constructor BMimeType( Mime_Type: PChar );
                    Destructor finishBMimeType; virtual;
                    Function SetTo( Mime_Type: PChar ): Status_T;
                    Procedure Unset;
                    Function InitCheck: Status_T; {const}
                   { These functions simply perform string manipulations }
                    Function GetType: PString; {const}
                    Function IsValid: Bool; {const}
                    Function IsSuperTypeOnly: Bool; {const}
                    Function IsInstalled: Bool; {const}
                    Function GetSuperType( Var Super_Type: BMimeType ): Status_T; {const}
                   { bool operator==(const BMimeType &type) const }
                   { bool operator==(const char *type) const }
                    Function Contains( Const _Type: BMimeType ): Bool; {const}
                   { These functions are for managing data in the meta mime file }
                    Function Install: Status_T;
                    Function Delete: Status_T;
                    Function GetIcon( Var Icon: BBitmap; Size: Icon_Size ): Status_T; {const}
                    Function GetPreferredApp( Signature: PChar; Verb: {=B_Open} App_Verb ): Status_T; {const}
                    Function GetAttrInfo( Var Info: BMessage ): Status_T; {const}
                    Function GetFileExtensions( Var Extensions: BMessage ): Status_T; {const}
                    Function GetShortDescription( Description: PString ): Status_T; {const}
                    Function GetLongDescription( Description: PString ): Status_T; {const}
                    Function GetSupportingApps( Var Signatures: BMessage ): Status_T; {const}
                    Function SetIcon( Const Icon: BBitmap; Size: Icon_Size ): Status_T;
                    Function SetPreferredApp( Signature: PString; Verb: {=B_Open} App_Verb ): Status_T;
                    Function SetAttrInfo( Const Info: BMessage ): Status_T;
                    Function SetFileExtensions( Const Extensions: BMessage ): Status_T;
                    Function SetShortDescription( Description: PString ): Status_T;
                    Function SetLongDescription( Description: PString ): Status_T;
                    Function GetInstalledSuperTypes( Var Super_Types: BMessage ): Status_T; {static}
                    Function GetInstalledTypes( Var Types: BMessage ): Status_T; {static}
                    Function GetInstalledTypes( Super_Type: PString; Var SubTypes: BMessage ): Status_T; {static}
                    Function GetWildcardApps( Var Wild_Ones: BMessage ): Status_T; {static}
                    Function IsValid( Data: PString ): Bool; {static}
                    Function GetAppHint( Var Ref: Entry_Ref ): Status_T; {const}
                    Function SetAppHint( Const Ref: Entry_Ref ): Status_T;
                   { for application signatures only. }
                    Function GetIconForType( _Type: PString; Var Icon: BBitmap; Which: Icon_Size ): Status_T; {const}
                    Function SetIconForType( _Type: PString; Const Icon: BBitmap; Which: Icon_Size ): Status_T;
                   { sniffer rule manipulation }
                    Function GetSnifferRule( Var _Result: BString ): Status_T; {const}
                    Function SetSnifferRule( Data: PString ): Status_T;
                    Function CheckSnifferRule( Rule: PString; Var ParseError: BString ): Status_T; {static}
                   { calls to ask the sniffer to identify the MIME type of a file or data in memory }
                    Function GuessMimeType( Const _File: Entry_Ref; Var _Result: BMimeType ): Status_T; {static}
                    Function GuessMimeType( Const Buffer; Length: Int32; Var _Result: BMimeType ): Status_T; {static}
                    Function GuessMimeType( FileName: PString; Var _Result: BMimeType ): Status_T; {static}
                    Function StartWatching( Target: BMessenger ): Status_T; {static}
                    Function StopWatching( Target: BMessenger ): Status_T; {static}
                   { Deprecated  Use SetTo instead. }
                    Function SetType( Mime_Type: PChar ): Status_T;
                   private
                   { friend class BAppFileInfo }
                   { friend class BRoster }
                   { friend class TRosterApp }
                   { friend class TMimeWorker }
                   { friend status_t _update_mime_info_(const char *, int32) }
                   { friend status_t _real_update_app_(BAppFileInfo *, const char *, bool) }
                    Procedure _Set_Local_Dispatch_Target_( Var Data: BMessenger; Data2: Dispatch_Function ); {static}
                    Procedure _Touch_;
                    Procedure _ReservedMimeType1; virtual;
                    Procedure _ReservedMimeType2; virtual;
                    Procedure _ReservedMimeType3; virtual;
                   { BMimeType &operator=(const BMimeType &) }
                    Constructor BMimeType( Const Data: BMimeType );
                    Procedure InitData( _Type: PString );
                    Function OpenFile( Create_File: {=false} Bool; Dev: {=-1} Dev_T ): Status_T; {const}
                    Function CloseFile: Status_T; {const}
                    Function GetSupportedTypes( Var Types: BMessage ): Status_T;
                    Function SetSupportedTypes( Const Types: BMessage ): Status_T;
                    Procedure MimeChanged( W: Int32; _Type: {=null} PString; Large: {=true} Bool ); {const}
                   private
                    fType: PChar;
                    fMeta: PBFile;
                    _Unused: Pointer;
                    fRef: Entry_Ref;
                    fWhere: Integer;
                    fCStatus: Status_T;
                    _Reserved_BMimeType: packed array [  1 .. 3 ] of UInt32;
                  End;

{----------------------------------------}
{ Volume.h - Copyright 1992-1998, Be Inc }
{----------------------------------------}

    Type
      BVolume = Class
                 public
                  Constructor BVolume;
                  Constructor BVolume( Dev: Dev_T );
                  Constructor BVolume( Const Vol: BVolume );
                  Destructor finishBVolume; virtual;
                  Function InitCheck: Status_T; {const}
                  Function SetTo( Dev: Dev_T ): Status_T;
                  Procedure Unset( Var Data );
                  Function Device: Dev_T; {const}
                  Function GetRootDirectory( Var Dir: BDirectory ): Status_T; {const}
                  Function Capacity: Off_T; {const}
                  Function FreeBytes: Off_T; {const}
                  Function GetName( Name: PString ): Status_T; {const}
                  Function SetName( Name: PString ): Status_T; {const}
                  Function GetIcon( Var Icon: BBitmap; Which: Icon_Size ): Status_T; {const}
                  Function IsRemovable: Bool; {const}
                  Function IsReadOnly: Bool; {const}
                  Function IsPersistant: Bool; {const}
                  Function IsShared: Bool; {const}
                  Function KnowsMime: Bool; {const}
                  Function KnowsAttr: Bool; {const}
                  Function KnowsQuery: Bool; {const}
                 { bool operator==(const BVolume &vol) const }
                 { bool operator!=(const BVolume &vol) const }
                 { BVolume & operator=(const BVolume &vol) }
                 private
                 { friend class BVolumeRoster }
                  Procedure _TurnUpTheVolume1; virtual;
                  Procedure _TurnUpTheVolume2; virtual;
                 {$IfNDef _PR3_Compatible_}
                  Procedure _TurnUpTheVolume3; virtual;
                  Procedure _TurnUpTheVolume4; virtual;
                  Procedure _TurnUpTheVolume5; virtual;
                  Procedure _TurnUpTheVolume6; virtual;
                  Procedure _TurnUpTheVolume7; virtual;
                  Procedure _TurnUpTheVolume8; virtual;
                 private
                 {$EndIf}
                  fDev: Dev_T;
                  fCStatus: Status_T;
                 {$IfNDef _PR3_Compatible_}
                  _Reserved_BVolume: packed array [ 1 .. 8 ] of Int32;
                 {$EndIf}
                End;

{-------------------------------------------}
{ Clipboard.h - Copyright 1995-1998, Be Inc }
{-------------------------------------------}

    Const
      B_Clipboard_Changed = 'CLCH';

    Type
      PBClipboard = ^BClipboard;
      BClipboard = Class
                    public
                     Constructor BClipboard( Name: PString; Transient: {=false} Bool );
                     Destructor finishBClipboard; virtual;
                     Function Name: PString; {const}
                     Function LocalCount: UInt32; {const}
                     Function SystemCount: UInt32; {const}
                     Function StartWatching( Target: BMessenger ): Status_T;
                     Function StopWatching( Target: BMessenger ): Status_T;
                     Function Lock: Bool;
                     Procedure Unlock;
                     Function IsLocked: Bool; {const}
                     Function Clear: Status_T;
                     Function Commit: Status_T;
                     Function Revert: Status_T;
                     Function DataSource: BMessenger; {const}
                     Function GetData: PBMessage; {const}
                    private
                     Constructor BClipboard( Const Data: BClipboard );
                    { BClipboard &operator=(const BClipboard &) }
                     Procedure _ReservedClipboard1; virtual;
                     Procedure _ReservedClipboard2; virtual;
                     Procedure _ReservedClipboard3; virtual;
                     Function AssertLocked: Bool; {const}
                     Function DownloadFromSystem( Force: {=false} Bool ): Status_T;
                     Function UploadToSystem: Status_T;
                    private
                     fCount: UInt32;
                     fData: PBMessage;
                     fLock: BLocker;
                     fClipHandler,
                     fDataSource: BMessenger;
                     fSystemCount: UInt32;
                     fName: PChar;
                     _Reserved_BClipboard: packed array [ 1 .. 4 ] of UInt32;
                   End;

    Var
      Be_Clipboard: PBClipboard; external LinkLib name 'be_clipboard';

{----------------------------------------}
{ Roster.h - Copyright 1995-1998, Be Inc }
{----------------------------------------}

    Const
      B_Launch_Mask = $3;
      B_Single_Launch = 0;
      B_Multiple_Launch = $1;
      B_Exclusive_Launch = $2;
      B_Background_App = $4;
      B_ArgV_Only = $8;
      _B_App_Info_Reserved1_ = $10000000;
     {enum}
      B_Request_Launched = $1;
      B_Request_Quit = $2;
      B_Request_Activated = $4;
     {enum}
      B_Some_App_Launched = 'BRAS';
      B_Some_App_Quit = 'BRAQ';
      B_Some_App_Activated = 'BRAW';
     {enum mtarget}
      Main_Messenger = 0; {?unspecified} {temp}
      Mime_Messenger = Succ( Main_Messenger );
      Use_Given = Succ( Mime_Messenger );

    Type
      App_Info = Class {structure} {temp}
                   Constructor App_Info;
                   Destructor finishApp_Info;
                  public
                   Thread: Thread_Id;
                   Team: Team_Id;
                   Port: Port_Id;
                   Flags: UInt32;
                   Ref: Entry_Ref;
                   Signature: packed array [ 1 .. B_Mime_Type_Length ] of Char;
                 End;
      MTarget = LongInt; {enum}
      PPString = ^PString;
      BRoster = Class
                 public
                  Constructor BRoster;
                  Destructor finishBRoster;
                 { Querying for apps }
                  Function IsRunning( Mime_Sig: PString ): Bool; {const}
                  Function IsRunning( Var Ref: Entry_Ref ): Bool; {const}
                  Function TeamFor( Mime_Sig: PString ): Team_Id; {const}
                  Function TeamFor( Var Ref: Entry_Ref ): Team_Id; {const}
                  Procedure GetAppList( Var Team_Id_List: BList ); {const}
                  Procedure GetAppList( Sig: PString; Var Team_Id_List: BList ); {const}
                  Function GetAppInfo( Sig: PString; Var Info: App_Info ): Status_T; {const}
                  Function GetAppInfo( Var Ref: Entry_Ref; Var Info: App_Info ): Status_T; {const}
                  Function GetRunningAppInfo( Team: Team_Id; Var Info: App_Info ): Status_T; {const}
                  Function GetActiveAppInfo( Var Info: App_Info ): Status_T; {const}
                  Function FindApp( Mime_Type: PString; Var App: Entry_Ref ): Status_T; {const}
                  Function FindApp( Var Ref, App: Entry_Ref ): Status_T; {const}
                 { Launching, activating, and broadcasting to apps }
                  Function Broadcast( Var Msg: BMessage ): Status_T; {const}
                  Function Broadcast( Var Msg: BMessage; Reply_To: BMessenger ): Status_T; {const}
                  Function StartWatching( Target: BMessenger; Event_Mask: {=B_Request_Launched or B_Request_Quit} UInt32 ): Status_T; {const}
                  Function StopWatching( Target: BMessenger ): Status_T; {const}
                  Function ActivateApp( Team: Team_Id ): Status_T; {const}
                  Function Launch( Mime_Type: PString; Var Initial_Msgs: {=null} BMessage; Var App_Team: {=null} Team_Id ): Status_T; {const}
                  Function Launch( Mime_Type: PString; Var Message_List: BList; Var App_Team: {=null} Team_Id ): Status_T; {const}
                  Function Launch( Mime_Type: PString; ArgC: Integer; Var Args: PString; Var App_Team: {=null} Team_Id ): Status_T; {const}
                  Function Launch( Const Ref: Entry_Ref; Const Initial_Message: {=null} BMessage; Var App_Team: {=null} Team_Id ): Status_T; {const}
                  Function Launch( Const Ref: Entry_Ref; Const Message_List: BList; Var App_Team: {=null} Team_Id ): Status_T; {const}
                  Function Launch( Const Ref: Entry_Ref; ArgC: Integer; Const Data1, Args; Var App_Team: {=null} Team_Id ): Status_T; {const}
                 { Recent document and app support }
                  Procedure GetRecentDocuments( Var RefList: BMessage; MaxCount: Int32; Const OfType, {=null} OpenedByAppSig: {=null} PString ); {const}
                  Procedure GetRecentDocuments( Var RefList: BMessage; MaxCount: Int32; Const OfTypeList: PStringArray; OfTypeListCount: Int32; Const OpenedByAppSig: {=null} PString ); {const}
                  Procedure GetRecentFolders( Var RefList: BMessage; MaxCount: Int32; OpenByAppSig: {=null} PString ); {const}
                  Procedure GetRecentApps( Var RefList: BMessage; MaxCount: Int32 ); {const}
                  Procedure AddToRecentDocuments( Const Doc: Entry_Ref; AppSig: {=null} PString ); {const}
                  Procedure AddToRecentFolder( Const Folder: Entry_Ref; AppSig: {=null} PString ); {const}
                 private
                 { friend class BApplication }
                 { friend class BWindow }
                 { friend class _BAppCleanup_ }
                 { friend int _init_roster_() }
                 { friend status_t _send_to_roster_(BMessage *, BMessage *, bool) }
                 { friend bool _is_valid_roster_mess_(bool) }
                 { friend status_t BMimeType::StartWatching(BMessenger) }
                 { friend status_t BMimeType::StopWatching(BMessenger) }
                 { friend status_t BClipboard::StartWatching(BMessenger) }
                 { friend status_t BClipboard::StopWatching(BMessenger) }
                  Function _StartWatching( T: MTarget; Var Roster_Mess: BMessenger; What: UInt32; Notify: BMessenger; Event_Mask: UInt32 ): Status_T; {const}
                  Function _StopWatching( T: MTarget; Var Roster_Mess: BMessenger; What: UInt32; Notify: BMessenger ): Status_T; {const}
                  Function AddApplication( Mime_Sig: PString; Var Ref: Entry_Ref; Flags: UInt32; Team: Team_Id; Thread: Thread_Id; Port: Port_Id; Full_Reg: Bool ): UInt32; {const}
                  Procedure SetSignature( Team: Team_Id; Mime_Sig: PString ); {const}
                  Procedure SetThread( Team: Team_Id; TID: Thread_Id ); {const}
                  Procedure SetThreadAndTeam( Entry_Token: UInt32; TID: Thread_ID; Team: Team_Id ); {const}
                  Procedure CompleteRegistration( Team: Team_Id; Thread: Thread_Id; Port: Port_ID ); {const}
                  Function IsAppPreRegistered( Var Ref: Entry_Ref; Team: Team_Id; Var Info: App_Info ): Bool; {const}
                  Procedure RemovePreRegApp( Entry_Token: UInt32 ); {const}
                  Procedure RemoveApp( Team: Team_Id ); {const}
                  Function xLaunchAppPrivate( Mime_Sig: PString; Const Ref: Entry_Ref; Var Msg_List: BList; CArgs: Integer; Var Args: PString; Var App_Team: Team_Id ): Status_T; {const}
                  Function UpdateActiveApp( Team: Team_Id ): Bool; {const}
                  Procedure SetAppFlag( Team: Team_Id; Flags: UInt32 ); {cost}
                  Procedure DumpRoster; {const}
                  Function Resolve_App( In_Type: PString; Const Ref: Entry_Ref; Var App_Ref: Entry_Ref; App_Sig: PString; Var App_Flags: UInt32; Var Was_Document: Bool ): Status_T; {const}
                  Function Translate_Ref( Const Ref: Entry_Ref; Var App_Meta: BMimeType; Var App_Ref: Entry_Ref; Var App_File: BFile; App_Sig: PString; Var Was_Document: Bool ): Status_T; {const}
                  Function Translate_Type( Mime_Type: PString; Var Mega: BMimeType; Var App_Ref: Entry_Ref; Var App_File: BFile; App_Sig: PString ): Status_T; {const}
                  Function Sniff_File( Const _File: Entry_Ref; Var FInfo: BNodeInfo; MimeType: PString ): Status_T; {const}
                  Function Is_Wildcard( Sig: PString ): Bool; {const}
                  Function Get_Unique_Supporting_App( Const Apps: BMessage; Out_Sig: PString ): Status_T; {const}
                  Function Get_Random_Supporting_App( Const Apps: BMessage; Out_Sig: PString ): Status_T; {const}
                  Function Build_Arg_Vector( Var Args: PString; Var PArgs: Integer; Const App_Ref, Doc_Ref: Entry_Ref ): PPString;
                  Function Sent_To_Running( Team: Team_Id; Const App_Ref: Entry_Ref; CArgs: Integer; Var Args: PString; Const Msg_List: BList; Const Ref: Entry_Ref ): Status_T; {const}
                  Procedure InitMessengers;
                 private
                  fMess,
                  fMimeMess: BMessenger;
                  _fReserved_BRoster: packed array [ 1 .. 3 ] of UInt32;
                End;

    Var
      Be_Roster: ^BRoster; external LinkLib name 'be_roster';

    Function _Init_Roster: Integer;
      Cdecl; external 'C' name '_init_roster_';

{---------------------------------------------}
{ Application.h - Copyright 1995-1998, Be Inc }
{---------------------------------------------}

    Type
      _Server_Heap_ = Class; {Structure} {temp}
      _Drag_Data_ = Class; {Structure} {temp}
      PBResources = ^BResources;
      PBApplication = ^BApplication;
      BApplication = Class( BLooper )
                      public
                       Constructor BApplication( Signature: PString );
                       Constructor BApplication( Signature: PString; Var Error: Status_T );
                       Destructor finishBApplication; virtual;
                      { Archiving }
                       Constructor BApplication( Var Data: BMessage );
                       Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                       Function Archive( Var Data: BMessage; Deep: {=true } Bool ): Status_T; virtual; {const}
                       Function InitCheck: Status_T; {const}
                      { App control and System Message handling }
                       Function Run: Thread_Id; virtual;
                       Procedure Quit; virtual;
                       Function QuitRequested: Bool; virtual;
                       Procedure Pulse; virtual;
                       Procedure ReadyToRun; virtual;
                       Procedure MessageReceived( Var Msg: BMessage ); virtual;
                       Procedure ArgvReceived( Argc: Int32; Var ArgV: PChar ); virtual;
                       Procedure AppActivated( Active: Bool ); virtual;
                       Procedure RefsReceived( Var A_Message: BMessage ); virtual;
                       Procedure AboutRequested; virtual;
                      { Scripting }
                       Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                      { Cursor control, window/looper list, and app info }
                       Procedure ShowCursor;
                       Procedure HideCursor;
                       Procedure ObscureCursor;
                       Function IsCursorHidden: Bool; {const}
                       Procedure SetCursor( Const Cursor );
                       Procedure SetCursor( Const Cursor: BCursor; Sync: {=true} Bool );
                       Function CountWindows: Int32; {const}
                       Function WindowAt( Index: Int32 ): PBWindow; {const}
                       Function CountLoopers: Int32; {const}
                       Function LooperAt( Index: Int32 ): PBLooper; {const}
                       Function IsLaunching: Bool; {const}
                       Function GetAppInfo( Var Info: App_Info ): Status_T; {const}
                       Function AppResources: PBResources; {static}
                       Procedure DispatchMessage( Var An_Event: BMessage; Var Handler: BHandler ); virtual;
                       Procedure SetPulseRate( Rate: BigTime_T );
                      { More scripting }
                       Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                      { reserved }
                       Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                      private
                      { typedef BLooper _inherited }
                      { friend class BWindow }
                      { friend class BView }
                      { friend class BBitmap }
                      { friend class BScrollBar }
                      { friend class BPrivateScreen }
                      { friend class _BAppServerLink_ }
                      { friend void _toggle_handles_(bool) }
                       Constructor BApplication( Signature: UInt32 );
                       Constructor BApplication( Const Data: BApplication );
                      { BApplication &operator=(const BApplication &) }
                       Procedure _ReservedApplication1; virtual;
                       Procedure _ReservedApplication2; virtual;
                       Procedure _ReservedApplication3; virtual;
                       Procedure _ReservedApplication4; virtual;
                       Procedure _ReservedApplication5; virtual;
                       Procedure _ReservedApplication6; virtual;
                       Procedure _ReservedApplication7; virtual;
                       Procedure _ReservedApplication8; virtual;
                       Function ScriptReceived( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): Bool; virtual;
                       Procedure Run_Taks;
                       Procedure InitData( Signature: PString; Var Error: Status_T );
                       Procedure BeginRectTracking( R: BRect; TrackWhole: Bool );
                       Procedure EndRectTracking;
                       Procedure Get_Scs;
                       Procedure Setup_Server_Heaps;
                       Function Rw_Offs_To_Ptr( Offset: UInt32 ): Pointer;
                       Function Ro_Offs_To_Ptr( Offset: UInt32 ): Pointer;
                       Function Global_Ro_Offs_To_Ptr( Offset: UInt32 ): Pointer;
                       Procedure Connect_To_App_Server;
                       Procedure Send_Drag( Var Msg: BMessage; Vs_Token: Int32; Offset: BPoint; Drag_Rect: BRect; Var Reply_To_BHandler );
                       Procedure Send_Drag( Var Msg: BMessage; Vs_Token: Int32; Offset: BPoint; Bitmap_Token: Int32; DragMode: Drawing_Mode; Var Reply_To: BHandler );
                       Procedure Write_Drag( Var Session: _BSession_; Var A_Message: BMessage );
                       Function Quit_All_Windows( Force: Bool ): Bool;
                       Function Window_Quit_Loop( Data1, Data2: Bool ): Bool;
                       Procedure Do_Argv( Var Msg: BMessage );
                      {$IfNDef Fix_For_4_6}
                       Procedure SetAppCursor;
                      {$EndIf}
                       Function InitialWorkspace: UInt32;
                       Function Count_Windows( Incl_Menus: Bool ): Int32; {const}
                       Function Window_At( Index: UInt32; Incl_Menus: Bool ): PBWindow; {const}
                       Function Get_Window_List( Var List: BList; Incl_Menus: Bool ): Status_T; {const}
                       Function Async_Quit_Entry( Var Data ): Int32; {static}
                      private
                       _App_Resources: PBResources; {static}
                       _App_Resources_Lock: BLocker; {static}
                       fAppName: PString;
                       fServerFrom,
                       fServerTo: Int32;
                      {$IfNDef Fix_For_4_6}
                       fCursorData: Pointer;
                      {$Else}
                       _Unused1: Pointer;
                      {$EndIf}
                       fServerHeap: ^_Server_Heap_;
                       fPulseRate: BigTime_T;
                       fInitialWorkspace: UInt32;
                       fDraggedMessage: ^_Drag_Data_;
                       fPulseRunner: PBMessageRunner;
                       fInitError: Status_T;
                       _Reserved_BApplication: packed array [ 1 .. 11 ] of UInt32;
                       fReadyToRunCalled: Bool;
                     End;

    Var
      Be_App: PBApplication; external LinkLib name 'be_app';
      Be_App_Messenger: BMessenger; external LinkLib name 'be_app_messenger';

{----------------------------------------------}
{ PropertyInfo.h - Copyright 1997-1998, Be Inc }
{----------------------------------------------}

    Const
     {enum Value_Kind}
      B_Command_Kind = 0;
      B_Type_Code_Kind = 1;
      B_Property_Info_Type = 'SCTD';

    Type
      _oProperty_Info_ = Class; {old_property_Info} {structure} {temp}
      Field_Pair = packed Record
                            Name: PChar; {name of entry in message}
                            CType: Type_Code; { type_code of entry in message}
                          End;
      Compound_Type = packed Record
                               Pairs: packed array [ 1 .. 5 ] of Field_Pair;
                             End;
      Property_Info = packed Record
                               Name: PChar;
                               Commands,
                               Specifiers: packed array [ 1 .. 10 ] of UInt32;
                               Usage: PString;
                               Extra_Data: UInt32;
                               _Types: packed array [ 1 .. 10 ] of UInt32;
                               CTypes: packed array [ 1 .. 3 ] of Compound_Type;
                               _Reserved: packed array [ 1 .. 10 ] of UInt32;
                             End;
      Value_Kind = LongInt;
      Value_Info = packed Record
                            Name: PString;
                            Value: UInt32;
                            Kind: Value_Kind;
                            Usage: PString;
                            Extra_Data: UInt32;
                            _Reserved: packed array [ 1 .. 10 ] of UInt32;
                          End;
      PProperty_Info = ^Property_Info;
      PValue_Info = ^Value_Info;
      P_oProperty_Info_ = ^_oProperty_Info_;
      BPropertyInfo = Class( BFlattenable )
                       public
                        Constructor BPropertyInfo( Var P: {=null} Property_Info; Var CI: {=null} Value_Info; Free_On_Delete: {=false} Bool );
                        Destructor finishBPropertyInfo; virtual;
                        Function FindMatch( Var Msg: BMessage; Index: Int32; Var Spec: BMessage; Form: Int32; Prop: PString; Data: {=null} Pointer ): Int32; virtual; {const}
                        Function IsFixedSize: Bool; virtual; {const}
                        Function TypeCode: Type_Code; virtual; {const}
                        Function FlattenedSize: sSize_T; virtual; {const}
                        Function Flatten( Var Buffer; Size: sSize_T ): Status_T; virtual; {const}
                        Function AllowsTypeCode( Code: Type_Code ): Bool; virtual; {const}
                        Function Unflatten( C: Type_Code; Const Buf; S: sSize_T ): Status_T; virtual;
                        Function Properties: PProperty_Info; {const}
                        Function Values: PValue_Info; {const}
                        Function CountProperties: Int32; {const}
                        Function CountValues: Int32; {const}
                        Procedure PrintToStream; {const}
                       protected
                        Function FindCommand( Data1: UInt32; Data2: Int32; Var Data3: Property_Info ): Bool; {static}
                        Function FindSpecifier( Data1: UInt32; Var Data2: Property_Info ): Bool; {static}
                       private
                        Procedure _ReservedPropertyInfo1; virtual;
                        Procedure _ReservedPropertyInfo2; virtual;
                        Procedure _ReservedPropertyInfo3; virtual;
                        Procedure _ReservedPropertyInfo4; virtual;
                        Constructor BPropertyInfo( Const Data: BPropertyInfo );
                       { BPropertyInfo &operator=(const BPropertyInfo &) }
                        Procedure FreeMem;
                        Procedure FreeInfoArray( Var P: Property_Info; Data: Int32 );
                        Procedure FreeInfoArray( Var P: Value_Info; Data: Int32 );
                        Procedure FreeInfoArray( Var P: _oProperty_Info_; Data: Int32 );
                        Function ConvertToNew( Const P: _oProperty_Info_ ): PProperty_Info; {static}
                        Function ConvertFromNew( Const P: Property_Info ): P_oProperty_Info_; {static}
                       private
                        fPropInfo: PProperty_Info;
                        fValueInfo: PValue_Info;
                        fPropCount: Int32;
                        fInHeap,
                        fOldInHeap: Bool;
                        fValueCount: UInt16;
                        fOldPropInfo: P_oProperty_Info_;
                        _Reserved_BPropertyInfo: packed array [ 1 .. 4 ] of UInt32;
                       { Deprecated }
                       private
                        Function PropertyInfo: PProperty_Info; {const}
                        Constructor BProperyInfo( Var P: Property_Info; Free_On_Delete: Bool );
                        Function MatchCommand( Data1: UInt32; Data2: Int32; Var Data3: Property_Info ): bool; {static}
                        Function MatchSpecifier( Data1: UInt32; Var Data2: Property_Info ): Bool; {static}
                      End;

{-----------------------------------------}
{ Picture.h - Copyright 1995-1998, Be Inc }
{-----------------------------------------}

    Type
      _BPictureExtent_ = Class; {structure} {temp}
      P_BPictureExtent_ = ^_BPictureExtent_;
      BPicture = Class( BArchivable )
                  public
                   Constructor BPicture;
                   Constructor BPicture( Const Original: BPicture );
                   Constructor BPicture( Var Data: BMessage );
                   Destructor finishBPicture; virtual;
                   Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                   Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                   Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                   Function Play( Var CallBackTable: Pointer; TableEntries: Int32; Var UserData ): Status_T;
                   Function Flatten( Var Stream: BDataIO ): Status_T;
                   Function UnFlatten( Var Stream: BDataIO ): Status_T;
                  private
                  { friend class BWindow }
                  { friend class BView }
                  { friend class BPrintJob }
                   Procedure _ReservedPicture1; virtual;
                   Procedure _ReservedPicture2; virtual;
                   Procedure _ReservedPicture3; virtual;
                  { BPicture &operator=(const BPicture &) }
                   Procedure Init_Data;
                   Procedure Import_Data( Const Data; Size: Int32; Var Subs: PBPicture; SubCount: Int32 );
                   Procedure Import_Old_DatA( Const Data; Size: Int32 );
                   Procedure Set_Token( Token: Int32 );
                   Function Assert_Local_Copy: Bool;
                   Function Assert_Old_Local_Copy: Bool;
                   Function Assert_Server_Copy: Bool;
                  {Deprecated API}
                   Constructor BPicture( Const Data; Size: Int32 );
                   Function Data: Pointer; {const}
                   Function DataSize: Int32; {const}
                   Procedure USurp( Var LameDuck: BPicture );
                   Function Step_Down: PBPicture;
                  private
                   Token: Int32;
                   Extent: P_BPictureExtent_;
                   usurped: PBPicture;
                   _Reserved_BPicture: packed array [ 1 .. 3 ] of UInt32;
                 End;

{-------------------------------------}
{ Box.h - Copyright 1993-1998, Be Inc }
{-------------------------------------}

    Type
      BBox = Class( BView )
              public
               Constructor BBox( _Bounds: BRect; _Name: {=null} PString; ResizeFlags, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw or B_Frame_Events or B_Navigable_Jump} UInt32; Border: {=B_Fancy_Border} Border_Style );
               Destructor finishBBox; virtual;
              { Archiving }
               Constructor BBox( Var Data: BMessage );
               Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
               Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
              { BBox guts }
               Procedure SetBorder( Style: Border_Style ); virtual;
               Function Border: Border_Style; {const}
               Procedure SetLabel( _Label: PString );
               Function SetLabel( Var View_Label: BView ): Status_T;
               Function GetLabel: PString; {const}
               Function LabelView: PBView; {const}
               Procedure Draw( _Bounds: BRect ); virtual;
               Procedure AttachedToWindow; virtual;
               Procedure DetachedFromWindow; virtual;
               Procedure AllAttached; virtual;
               Procedure AllDetached; virtual;
               Procedure FrameResized( New_Width, New_Height: Float ); virtual;
               Procedure MessageReceived( Var Msg: BMessage ); virtual;
               Procedure MouseDown( Pt: BPoint ); virtual;
               Procedure MouseUp( Pt: BPoint ); virtual;
               Procedure WindowActivated( State: Bool ); virtual;
               Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
               Procedure FrameMoved( New_Position: BPoint ); virtual;
               Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
               Procedure ResizeToPreferred; virtual;
               Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
               Procedure MakeFocus( State: {=true} Bool ); virtual;
               Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
              {reserved}
               Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
              private
               Procedure _ReservedBox1; virtual;
               Procedure _ReservedBox2; virtual;
              { BBox &operator=(const BBox &) }
               Procedure InitObject( Var Data: {=null} BMessage );
               Procedure DrawPlain;
               Procedure DrawFancy;
               Procedure ClearAnyLabel;
              private
               fLabel: PString;
               fBounds: BRect;
               fStyle: Border_Style;
               fLabelView: PBView;
               _Reserved_BBox: packed array [ 1 .. 1 ] of UInt32;
             End;

{------------------------------------------------}
{ ChannelControl.h - Copyright 1998-1999, Be Inc }
{------------------------------------------------}

    Type
      PInt32 = ^Int32;
      BChannelControl = Class( BControl )
                         public
                          Constructor BChannelControl( NewFrame: BRect; NewName, NewLabel: PString; Var Model: BMessage; Channel_Count: {=1} Int32; Resize, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw} UInt32 );
                          Constructor BChannelControl( Var From: BMessage );
                          Destructor finishBChannelControl; virtual;
                          Function Archive( Var Into: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                          Procedure Draw( Area: BRect ); virtual; {=0}
                          Procedure MouseDown( Where: BPoint ); virtual; {=0}
                          Procedure KeyDown( Bytes: PChar; Size: Int32 ); virtual; {=0}
                          Procedure FrameResized( Width, Height: Float ); virtual;
                          Procedure SetFont( Const Font: BFont; Mask: {=B_Font_All} UInt32 ); virtual;
                          Procedure AttachedToWindow; virtual;
                          Procedure DetachedFromWindow; virtual;
                          Procedure ResizeToPreferred; virtual;
                          Procedure GetPreferredSize( Var Width, Height: Float ); virtual; {=0}
                          Procedure MessageReceived( Var _Message: BMessage ); virtual;
                          Function ResolveSpecified( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                          Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                          Procedure SetModificationMessage( Var _Message: BMessage ); virtual;
                          Function ModificationMessage: PBMessage; {const}
                          Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                         { Perform a full-fledged channel invocation.  These
                           methods are just like Invoke() and InvokeNotify(),
                           but include information about all of the channels
                           in the control. }
                          Function InvokeChannel( Var Msg: {=null} BMessage; From_Channel, {=0} Channel_Count: {=-1} Int32; Const In_Mask: {=null} Bool ): Status_T; virtual;
                          Function InvokeNotifyChannel( Var Msg: {=null} BMessage; From_Channel, {=0} Channel_Count: {=-1} Int32; Const In_Mask: {=null} Bool ): Status_T;
                          Procedure SetValue( _Value: Int32 ); virtual; { SetCurrentChannel determines which channel }
                          Function SetCurrentChannel( Channel: Int32 ): Status_T; virtual;
                          Function CurrentChannel: Int32; {const}
                          Function CountChannels: Int32; virtual; {const}
                          Function MaxChannelCount: Int32; virtual; {const=0}
                          Function SetChannelCount( Channel_Count: Int32 ): Status_T; virtual;
                          Function ValueFor( Channel: Int32 ): Int32; {const}
                          Function GetValue( Var Out_Values: Int32; From_Channel, Channel_Count: Int32 ): Int32; virtual; {const}
                          Function SetValueFor( Channel, _Value: int32 ): Status_T;
                          Function SetValue( From_Channel, Channel_Count: Int32; Const In_Values: Int32 ): Status_T; virtual;
                          Function SetAllValue( Values: Int32 ): Status_T;
                          Function SetLimitsFor( Channel, Minimum, Maximim: Int32 ): Status_T;
                          Function GetLimitsFor( Channel: Int32; Var Minimum, Maximum: Int32 ): Status_T; {const}
                          Function SetLimitsFor( From_Channel, Channel_Count: Int32; Const Minimum, Maximum: Int32 ): Status_T; virtual;
                          Function GetLimitsFor( From_Channel, Channel_Count: Int32; Var Minimum, Maximum: Int32 ): Status_T; virtual; {const}
                          Function SetLimits( Minimum, Maximum: Int32 ): Status_T;
                          Function GetLimits( Var OutMinimum, OutMaximum: Int32 ): Status_T; {const}
                          Function SupportsIndividualLimits: Bool; virtual; {const = 0}
                          Function SetLimitLabels( Const Min_Lable, Max_Label: PString ): Status_T; virtual;
                          Function MinLimitLabel: PString; {const}
                          Function MaxLimitLabel: PString; {const}
                          Function SetLimitLabelsFor( Channel: Int32; MinLabel, MaxLabel: PString ): Status_T; virtual;
                          Function SetLimitLabelsFor( From_Channel, Channel_Count: Int32; MinLabel, MaxLabel: PString ): Status_T; virtual;
                          Function MinLimitLabelFor( Channel: Int32 ): PString; {const}
                          Function MaxLimitLabelFor( Channel: Int32 ): PString; {const}
                         private
                          Constructor BChannelControl( Const Data: BChannelControl ); {unimplemented}
                         { BChannelControl & operator=( const BChannelControl &); } {unimplemented}
                          Function _Reserverd_ChannelControl_0{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_1{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_2{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_3{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_4{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_5{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_6{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_7{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_8{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_9{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_10{void *, ...}: Status_T; virtual;
                          Function _Reserverd_ChannelControl_11{void *, ...}: Status_T; virtual;
                         protected
                          Function MinLimitList: PInt32; {inline}
                          Function MaxLimitList: PInt32; {inline}
                          Function ValueList: PInt32; {inline}
                         private
                          _M_Channel_Count,
                          _M_Value_Channel: Int32;
                          _M_Channel_Min,
                          _M_Channel_Max,
                          _M_Channel_Val: PInt32;
                          _M_Min_Label,
                          _M_Max_Label: BString;
                          _M_Multi_Labels: Pointer;
                          fModificationMsg: PBMessage;
                          _Reserved_BChannelControl: packed array [ 1 .. 15 ] of UInt32;
                          Function StuffValues( From_Channel, Channel_Count: Int32; Const In_Values: Int32 ): Status_T;
                        End;

{-----------------------------------------------}
{ ChannelSlider.h - Copyright 1998-1999, Be Inc }
{-----------------------------------------------}

    Type
      BChannelSlider = Class( BChannelControl )
                        public
                         Constructor BChannelSlider( Area: BRect; NewName, NewLabel: PString; Var Model: BMessage; Channels: {=1} Int32; Resize, {=B_Follow_Left or B_Follow_Top} NewFlags: {=B_Will_Draw} UInt32 );
                         Constructor BChannelSlider( Area: BRect; NewName, NewLabel: PString; Var Model: BMessage; O: Orientation; Channels: {=1} Int32; Resize, {=B_Follow_Left or B_Follow_Top} NewFlags: {=B_Will_Draw} UInt32 );
                         Constructor BChannelSlider( Var From: BMessage );
                         Destructor finishBChannelSlider; virtual;
                         Function Instantiate( Var From: BMessage ): PBArchivable; {static}
                         Function Archive( Var Into: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                         Function GetOrientation: Orientation; virtual; {const}
                         Procedure GetOrientation( O: Orientation );
                         Function MaxChannelCount: Int32; virtual; {const}
                         Function SupportsIndividualLimits: Bool; virtual; {const}
                         Procedure AttachedToWindow; virtual;
                         Procedure AllAttached; virtual;
                         Procedure DetachedFromWindow; virtual;
                         Procedure AllDetached; virtual;
                         Procedure MessageReceived( Var Msg: BMessage ); virtual;
                         Procedure Draw( Area: BRect ); virtual;
                         Procedure MouseDown( Where: BPoint ); virtual;
                         Procedure MouseUp( Pt: BPoint ); virtual;
                         Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const _Message: BMessage ); virtual;
                         Procedure WindowActivated( State: Bool ); virtual;
                         Procedure KeyDown( Bytes: PChar; NumBytes: Int32 ); virtual;
                         Procedure KeyUp( Bytes: PChar; NumBytes: Int32 ); virtual;
                         Procedure FrameResized( Width, Height: Float ); virtual;
                         Procedure SetFont( Const Font: BFont; Mask: {=B_Font_All} UInt32 ); virtual;
                         Procedure MakeFocus( FocusState: {=true} Bool ); virtual;
                         Procedure SetEnabled( _On: Bool ); virtual;
                         Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                         Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                         Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                        { Perform rendering for an entire slider channel }
                         Procedure DrawChannel( Var Into: BView; Channel: Int32; Area: BRect; Pressed: Bool ); virtual;
                        { Draw the groove that appears behind a channel's thumb }
                         Procedure DrawGroove( Var Into: BView; Channel: Int32; Tl, Br: BPoint ); virtual;
                        { Draw the thumb for a single channel }
                         Procedure DrawThumb( Var Into: BView; Channel: Int32; Where: BPoint; Pressed: Bool ); virtual;
                         Function ThumbFor( Channel: Int32; Pressed: Bool ): PBBitmap; virtual; {const}
                         Function ThumbFrameFor( Channel: Int32 ): BRect; virtual;
                         Function ThumbDeltaFor( Channel: Int32 ): Float; virtual;
                         Function ThumbRangeFor( Channel: Int32 ): Float; virtual;
                        private
                        { typedef BChannelControl inherited }
                         Constructor BChannelSlider( Const Data: BChannelSlider ); {unimplemented}
                        { BChannelSlider& operator=( const BChannelSlider &) } {unimplemented}
                         Function _Reserved_BChannelSlider_0{void *,...}: Status_T; virtual;
                         Function _Reserved_BChannelSlider_1{void *,...}: Status_T; virtual;
                         Function _Reserved_BChannelSlider_2{void *,...}: Status_T; virtual;
                         Function _Reserved_BChannelSlider_3{void *,...}: Status_T; virtual;
                         Function _Reserved_BChannelSlider_4{void *,...}: Status_T; virtual;
                         Function _Reserved_BChannelSlider_5{void *,...}: Status_T; virtual;
                         Function _Reserved_BChannelSlider_6{void *,...}: Status_T; virtual;
                         Function _Reserved_BChannelSlider_7{void *,...}: Status_T; virtual;
                        private
                         _M_BaseLine,
                         _M_LineFeed: Float;
                         _M_Left_Knob,
                         _M_Mid_Knob,
                         _M_Right_Knob,
                         _M_Backing: PBBitmap;
                         _M_Backing_View: PBView;
                         _M_Vertical: Bool;
                         _M_Padding_: packed array [ 1 .. 3 ] of Bool;
                         _M_Click_Delta: BPoint;
                         fCurrentChannel: Int32;
                         fAllChannels: Bool;
                         fInitialValues: PInt32;
                         fMinPoint: Float;
                         fFocusChannel: Int32;
                         _Reserved_BChannelSlider: packed array [ 1 .. 12 ] of UInt32;
                         Procedure InitData;
                         Procedure FinishChange;
                         Procedure UpdateFontDimens;
                         Procedure DrawThumbs;
                         Procedure DrawThumbFrame( Var Where: BView; Const Area: BRect );
                         Function Vertical: Bool;
                         Procedure Redraw;
                         Procedure MouseMovedCommonI( Data1, Data2: BPoint );
                       End;

{------------------------------------------}
{ CheckBox.h - Copyright 1992-1998, Be Inc }
{------------------------------------------}

    Type
      BCheckBox = Class( BControl )
                   public
                    Constructor BCheckBox( NewFrame: BRect; NewName, NewLabel: PString; Var _Message: BMessage; ResizeMask, {=B_Follow_Left or B_Follow_Type} _Flags: {=B_Will_Draw or B_Navigable} UInt32 );
                    Destructor finishBCheckBox; virtual;
                   {Archiving}
                    Constructor BCheckBox( Var Data: BMessage );
                    Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                    Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                    Procedure Draw( UpdateRect: BRect ); virtual;
                    Procedure AttachedToWindow; virtual;
                    Procedure MouseDown( Where: BPoint ); virtual;
                    Procedure MessageReceived( Var Msg: BMessage ); virtual;
                    Procedure WindowActivated( State: Bool ); virtual;
                    Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                    Procedure MouseUp( Pt: BPoint ); virtual;
                    Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                    Procedure DetachedFromWindow; virtual;
                    Procedure SetValue( NewValue: Int32 ); virtual;
                    Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                    Procedure ResizeToPreferred; virtual;
                    Function Invoke( Var Msg: {=Null} BMessage ): Status_T; virtual;
                    Procedure FrameMoved( New_Position: BPoint ); virtual;
                    Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                    Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                    Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                    Procedure MakeFocus( State: {=true} Bool ); virtual;
                    Procedure AllAttached; virtual;
                    Procedure AllDetached; virtual;
                   {reserved}
                    Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                   private
                    Procedure _ReservedCheckBox1; virtual;
                    Procedure _ReservedCheckBox2; virtual;
                    Procedure _ReservedCheckBox3; virtual;
                   { BCheckBox &operator=(const BCheckBox &) }
                   private
                    fOutlined: Bool;
                    _Reserved_BCheckBox: packed array [ 1 .. 2 ] of UInt32;
                  End;

{----------------------------------------------}
{ ColorControl.h - Copyright 1996-1998, Be Inc }
{----------------------------------------------}

   {layout options for the color control}
    Const
     {enum Color_Control_Layout}
      B_Cells_4x64 = 4;
      B_Cells_8x32 = 8;
      B_Cells_16x16 = 16;
      B_Cells_32x8 = 32;
      B_Cells_64x4 = 64;

    Type
      Color_Control_Layout = LongInt;
      Track_State = packed Record
                             Orig_Color,
                             Cur_Color,
                             Prev_Color,
                             Bar_Index: Int32;
                             Active_Area,
                             R: BRect;
                             RGB: RGB_Color;
                             CSpace: Color_Space;
                           End;
      PTrack_State = ^Track_State;
      PBTextControl = ^BTextControl;
      BColorControl = Class( BControl )
                       public
                        Constructor BColorControl( Start: BPoint; LayOut: Color_Control_Layout; Cell_Size: Float; NewName: PString; Var _Message: {=null} BMessage; Use_Offscreen: {=false} Bool );
                        Destructor finishBColorControl; virtual;
                        Constructor BColorControl( Var Data: BMessage );
                        Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                        Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                        Procedure SetValue( Color_Value: Int32 ); virtual;
                        Procedure SetValue( Color: RGB_Color ); {inline}
                        Function ValueAsColor: RGB_Color;
                        Procedure SetEnabled( State: Bool ); virtual;
                        Procedure AttachedToWindow; virtual;
                        Procedure MessageReceived( Var Msg: BMessage ); virtual;
                        Procedure Draw( UpdateRect: BRect ); virtual;
                        Procedure MouseDown( Where: BPoint ); virtual;
                        Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                        Procedure SetCellSize( Size: Float ); virtual;
                        Function CellSize: Float; {const}
                        Procedure SetLayout( Layout: Color_Control_Layout ); virtual;
                        Function GetLayout: Color_Control_Layout; {const}
                        Procedure WindowActivated( State: Bool ); virtual;
                        Procedure MouseUp( Pt: BPoint ); virtual;
                        Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                        Procedure DetachedFromWindow; virtual;
                        Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                        Procedure ResizeToPreferred; virtual;
                        Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                        Procedure FrameMoved( New_Position: BPoint ); virtual;
                        Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                        Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                        Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                        Procedure MakeFocus( State: {=true} Bool ); virtual;
                        Procedure AllAttached; virtual;
                        Procedure AllDetached; virtual;
                       {reserved}
                        Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                       private
                        Procedure _ReservedColorControl1; virtual;
                        Procedure _ReservedColorControl2; virtual;
                        Procedure _ReservedColorControl3; virtual;
                        Procedure _ReservedColorControl4; virtual;
                       { BColorControl &operator=(const BColorControl &) }
                        Procedure LayoutView( Calc_Frame: Bool );
                        Procedure UpdateOffscreen;
                        Procedure UpdateOffscreen( Update: BRect );
                        Procedure DrawColorArea( Var Target: BView; Update: BRect );
                        Procedure ColorRamp( R, Where: BRect; Var Target: BView; C: RGB_Color; Flag: Int16; Focused: Bool );
                        Procedure KbAdjustColor( Key: UInt32 );
                        Function Key_Down32( Key: UInt32 ): Bool;
                        Function Key_Down8( Key: UInt32 ): Bool;
                        Function CalcFrame( Start: BPoint; Layout: Color_Control_Layout; Size: Int32 ): BRect; {static}
                        Procedure InitData( Layout: Color_Control_Layout; Size: Float; Use_Offscreen: Bool; Var Data: {=null} BMessage );
                        Procedure DoMouseMoved( Pt: BPoint );
                        Procedure DoMouseUp( Pt: BPoint );
                       private
                        fCellSize: Float;
                        fRows,
                        fColumns: Int32;
                        fRedText,
                        fGreenText,
                        fBlueText: PBTextControl;
                        fBitmap: PBBitmap;
                        fOffscreenView: PBView;
                        fLastMode: Color_Space;
                        fRound: Float;
                        fFocusedComponent,
                        fCachedIndex: Int32;
                        _Reserved_BColorControl: packed array [ 1 .. 3 ] of UInt32;
                        fTState: PTrack_State;
                        fUnused, {fTracking}
                        fFocused,
                        fRetainCache,
                        fFastSet: Bool;
                      End;

{-------------------------------}
{ Deskbar.h - Copyright, Be Inc }
{-------------------------------}

    Const
     {enum deskbar_location}
      B_Deskbar_Top = 0; {?unspecified} {temp}
      B_Deskbar_Bottom = Succ( B_Deskbar_Top );
      B_Deskbar_Left_Top = Succ( B_Deskbar_Bottom );
      B_Deskbar_Right_Top = Succ( B_Deskbar_Left_Top );
      B_Deskbar_Left_Bottom = Succ( B_Deskbar_Right_Top );
      B_Deskbar_Right_Bottom = Succ( B_Deskbar_Left_Bottom );

    Type
      Deskbar_Location = LongInt;
      PBMessenger = ^BMessenger;
      BDeskbar = Class
                  public
                   Constructor BDeskbar;
                   Destructor finishBDeskbar;
                   Function Frame: BRect; {const}
                   Function GetLocation( Var IsExpanded: {=null} Bool ): Deskbar_Location; {const}
                   Function SetLocation( Location: Deskbar_Location; Expanded: {=false} Bool ): Status_T;
                   Function IsExpanded: Bool; {const}
                   Function Expand( YN: Bool ): Status_T;
                   Function GetItemInfo( Id: Int32; Const Name: PString ): Status_T; {const}
                   Function GetItemInfo( Name: PString; Var Id: Int32 ): Status_T; {const}
                   Function HasItem( Id: Int32 ): Bool; {const}
                   Function HasItem( Name: PString ): Bool; {const}
                   Function CountItems: UInt32; {const}
                   Function AddItem( Var ArchivableView: BView; Var Id: {=null} Int32 ): Status_T;
                   Function AddItem( Var AddOn: Entry_Ref; Var Id: {=null} Int32 ): Status_T;
                   Function RemoveItem( Id: Int32 ): Status_T;
                   Function RemoveItem( Name: PString ): Status_T;
                  private
                   fMessenger: PBMessenger;
                   _Reserved_BDeskbar: packed array [ 1 .. 12 ] of UInt32;
                 End;

{-----------------------------------------}
{ Dragger.h - Copyright 1997-1998, Be Inc }
{-----------------------------------------}

    Const
     {enum Relation}
      Target_Unknown = 0; {?unspecified} {temp}
      Target_Is_Child = Succ( Target_Unknown );
      Target_Is_Parent = Succ( Target_Is_Child );
      Target_Is_Sibling = Succ( Target_Is_Parent );

    Type
      Relation = LongInt; {enum}
      PBPopUpMenu = ^BPopUpMenu;
      BDragger = Class( BView )
                  public
                   Constructor BDragger( NewBounds: BRect; Var Target: BView; rMask, {=B_Follow_None} _Flags: {=B_Will_Draw} UInt32 );
                   Constructor BDragger( Var Data: BMessage );
                   Destructor finishBDragger; virtual;
                   Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                   Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                   Procedure AttachedToWindow; virtual;
                   Procedure DetachedFromWindow; virtual;
                   Procedure Draw( Update: BRect ); virtual;
                   Procedure MouseDown( Where: BPoint ); virtual;
                   Procedure MouseUp( Pt: BPoint ); virtual;
                   Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                   Procedure MessageReceived( Var Msg: BMessage ); virtual;
                   Procedure FrameMoved( New_Position: BPoint ); virtual;
                   Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                   Function ShowAllDraggers: Status_T; {static} {system wide!}
                   Function HideAllDraggers: Status_T; {static} {system wide!}
                   Function AreDraggersDrawn: Bool; {static}
                   Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                   Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                   Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                   Procedure ResizeToPreferred; virtual;
                   Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                   Procedure MakeFocus( State: {=true} Bool ); virtual;
                   Procedure AllAttached; virtual;
                   Procedure AllDetached; virtual;
                   Function SetPopUp( Var Context_Menu: BPopUpMenu ): Status_T;
                   Function PopUp: PBPopUpMenu; {const}
                   Function InShelf: Bool; {const}
                   Function Terget: PBView; {const}
                   Function DragBitmap( Var Offset: BPoint; Var Mode: Drawing_Mode ): PBBitmap; virtual;
                  protected
                   Function IsVisibilityChanging: Bool; {const}
                  private
                  { friend class _TContainerViewFilter_ }
                  { friend class _rep_data_ }
                  { friend class BShelf }
                  { friend void _toggle_handles_(bool) }
                  { +virtual void _ReservedDragger1() }
                   Procedure _ReservedDragger2; virtual;
                   Procedure _ReservedDragger3; virtual;
                   Procedure _ReservedDragger4; virtual;
                  { BDragger &operator=(const BDragger &) }
                   Procedure ListManage( Data: Bool );
                   Function Determine_Relationship: Status_T;
                   Function SetViewToDrag( Var Target: BView ): Status_T;
                   Procedure SetShelf( Var Data: BShelf );
                   Procedure SetZombied( State: Bool );
                   Procedure BuildDefaultPopUp;
                   Procedure ShowPopUp( Var Target: BView; Where: BPoint );
                  private
                   sVisible: Bool; {static}
                   sInited: Bool; {static}
                   sLock: BLocker; {static}
                   sList: BList; {static}
                   fTarget: PBView;
                   fRelation: Relation;
                   fShelf2: PBShelf; {fShelf already defined}
                   fTransition,
                   fIsZombie: Bool;
                   fErrCount: Char;
                   _Unused2: Bool;
                   fBitmap: PBBitmap;
                   fPopUp: PBPopUpMenu;
                   _Reserved_BDragger: packed array [ 1 .. 3 ] of UInt32;
                 End;

{----------------------------------}
{ Input.h - Copyright 1998, Be Inc }
{----------------------------------}

    Const
     {enum input_method_op}
      B_Input_Method_Started = 0;
      B_Input_Method_Stopped = 1;
      B_Input_Method_Changed = 2;
      B_Input_Method_Location_Request = 3;
     {enum input_device_type}
      B_Pointing_Device = 0;
      B_Keyboard_Device = 1;
      B_Undefined_Device = 2;
     {enum input_device_notification}
      B_Input_Device_Added = $1;
      B_Input_Device_Started = $2;
      B_Input_Device_Stopped = $4;
      B_Input_Device_Removed = $8;

    Type
      Input_Method_Op = LongInt;
      Input_Device_Type = LongInt;
     { Note:  I don't know how to interpret these next 3 lines }
     { what == B_INPUT_DEVICES_CHANGED
       FindString("name", name_of_device);
       FindInt32("opcode", input_device_notification); }
      Input_Device_Notification = LongInt;
      PBInputDevice = ^BInputDevice;
      BInputDevice = Class
                      public
                       Destructor finishBInputDevice;
                       Function Name: PChar; {const}
                       Function GetType: Input_Device_Type; {const}
                       Function IsRunning: Bool; {const}
                       Function Start: Status_T;
                       Function Stop: Status_T;
                       Function Control( Code: UInt32; Var _Message: BMessage ): Status_T;
                       Function Start( _Type: Input_Device_Type ): Status_T; {static}
                       Function Stop( _Type: Input_Device_Type ): Status_T; {static}
                       Function Control( _Type: Input_Device_Type; Code: UInt32; Var _Message: BMessage ): Status_T; {static}
                      private
                      { friend BInputDevice* find_input_device(const char *name) }
                      { friend status_t get_input_devices(BList *list) }
                       Constructor BInputDevice;
                       Procedure Set_Name_And_Type( NewName: PString; _Type: Input_Device_Type );
                      private
                       fName: PChar;
                       fType: Input_Device_Type;
                       _Reserved: packed array [ 1 .. 4 ] of UInt32;
                     End;

    Function Find_Input_Device( Name: PString ): PBInputDevice;
      Cdecl; external LinkLib name 'find_input_device';

    Function Get_Input_Devices( Var List: BList ): Status_T;
      Cdecl; external LinkLib name 'get_input_devices';

    Function Watch_Input_Devices( Target: BMEssenger; Start: Bool ): Status_T;
      Cdecl; external LinkLib name 'watch_input_devices';

{------------------------------------------}
{ ListItem.h - Copyright 1996-1998, Be Inc }
{------------------------------------------}

    Type
      BListItem = Class( BArchivable )
                   public
                    Constructor BListItem( OutlineLevel: {=0} UInt32; Expanded: {=true} Bool );
                    Constructor BListItem( Var Data: BMessage );
                    Destructor finishBListItem; virtual;
                    Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                    Function Height: Float; {const}
                    Function Width: Float; {const}
                    Function IsSelected: Bool; {const}
                    Procedure Select;
                    Procedure Deselect;
                    Procedure SetEnabled( _On: Bool ); virtual;
                    Function IsEnabled: Bool; {const}
                    Procedure SetHeight( NewHeight: Float );
                    Procedure SetWidth( NewWidth: Float );
                    Procedure DrawItem( Var Owner: BView; Bounds: BRect; Complete: {=false} Bool ); virtual; {=0}
                    Procedure Update( Var Owner: BView; Const Font: BFont ); virtual;
                    Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                    Function IsExpanded: Bool; {const}
                    Procedure SetExpanded( Expanded: Bool );
                    Function OutlineLevel: UInt32; {const}
                   private
                   { friend class BOutlineListView }
                    Function HasSubitems: Bool; {const}
                    Procedure _ReservedListItem1; virtual;
                    Procedure _ReservedListItem2; virtual;
                    Constructor BListItem( Const Data: BListItem );
                   { BListItem &operator=(const BListItem &) }
                   { calls used by BOutlineListView }
                    Function IsItemVisible: Bool; {const}
                    Procedure SetItemVisible( Data: Bool );
                   private
                    fWidth,
                    fHeight: Float;
                    fLevel: UInt32;
                    _Reserved_BListItem: packed array [ 1 .. 2 ] of UInt32;
                    fSelected,
                    fEnabled,
                    fExpanded,
                    fHasSubitems: Bool; {:1}
                    fVisible: Bool; {:1}
                  End;
      BStringItem = Class( BListItem )
                     public
                      Constructor BStringItem( Text: PString; OutLine_Level: {=0} UInt32; Expanded: {=true} Bool );
                      Destructor finishBStringItem; virtual;
                      Constructor BStringItem( Var Data: BMessage );
                      Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                      Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                      Procedure DrawItem( Var Owner: BView; Frame: BRect; Complete: {=false} Bool ); virtual;
                      Procedure SetText( Text: PString ); virtual;
                      Function Text: PChar; {const}
                      Procedure Update( Var Owner: BView; Const Font: BFont ); virtual;
                      Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                     private
                      Procedure _ReservedStringItem1; virtual;
                      Procedure _ReservedStringItem2; virtual;
                      Constructor BStringItem( Const Data: BStringItem );
                     { BStringItem &operator=(const BStringItem &) }
                     private
                      fText: PChar;
                      fBaselineOffset: Float;
                      _Reserved_BStringItem: packed array [ 1 .. 2 ] of UInt32;
                    End;

{------------------------------------------}
{ ListView.h - Copyright 1992-1998, Be Inc }
{------------------------------------------}

    Const
     {enum list_view_type}
      B_Single_Selection_List = 0; {?unspecified} {temp}
      B_Multiple_Selection_List = Succ( B_Single_Selection_List );
     {enum MiscCode}
      B_No_Op = 0; {?unspecified} {temp}
      B_Replace_Op = Succ( B_No_Op );
      B_Move_Op = Succ( B_Replace_Op );
      B_Swap_Op = Succ( B_Move_Op );

    Type
      List_View_Type = LongInt; {enum}
      Track_Data = Class; {structure}
      PBListItem = ^BListItem;
      PPBListItem = ^PBListItem;
      DoForFunction2 = Function( Var Data: BListItem ): Bool;
      SortFunction = Function( Const Data1, Data2 ): Integer;
      MiscCode = LongInt; {enum}
      MiscData = packed Record {union} {?temp}
                          Spare: Record
                                   Data: packed array [ 1 .. 5 ] of Int32;
                                 End;
                          Replace: Record
                                     Index: Int32;
                                     Item: PBListItem;
                                   End;
                          Move: Record
                                  From,
                                  _To: Int32;
                                End;
                          Swap: Record
                                  A,
                                  B: Int32;
                                End;
                        End;
      PBScrollView = ^BScrollView;
      PTrack_Data = ^Track_Data;
      BListView = Class( BView{, BInvoker} )
                   public
                    Constructor BListView( _Frame: BRect; _Name: PString; _Type: {=B_Single_Selection_List} List_View_Type; ResizeMask, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw or B_Frame_Events or B_Navigable} UInt32 );
                    Constructor BListView( Var Data: BMessage );
                    Destructor finishBListView; virtual;
                    Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                    Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                    Procedure Draw( UpdateRect: BRect ); virtual;
                    Procedure MessageReceived( Var Msg: BMessage ); virtual;
                    Procedure MouseDown( Where: BPoint ); virtual;
                    Procedure KeyDown( Bytes: PString; NumBytes:Int32 ); virtual;
                    Procedure MakeFocus( State: {=true} Bool ); virtual;
                    Procedure FrameResized( NewWidth, NewHeight: Float ); virtual;
                    Procedure TargetedByScrollView( Var Scroller: BScrollView ); virtual;
                    Procedure ScrollTo( X, Y: Float ); {inline}
                    Procedure ScrollTo( Where: BPoint ); virtual;
                    Function AddItem( Var Item: BListItem ): Bool; virtual;
                    Function AddItem( Var Item: BListItem; AtIndex: Int32 ): Bool; virtual;
                    Function AddList( Var NewItems: BList ): Bool; virtual;
                    Function AddList( Var NewItems: BList; AtIndex: Int32 ): Bool; virtual;
                    Function RemoveList( Var Item: BListItem ): Bool; virtual;
                    Function RemoveItem( Index: Int32 ): PBListItem; virtual;
                    Function RemoveItems( Index, Count: Int32 ): Bool; virtual;
                    Procedure SetSelectionMessage( Var _Message: BMessage ); virtual;
                    Procedure SetInvocationMessage( Var _Message: BMessage ); virtual;
                    Function SelectionMessage: PBMessage; {const}
                    Function SelectionCommand: UInt32; {const}
                    Function InvocationMessage: PBMessage; {const}
                    Function InvocationCommand: UInt32; {const}
                    Procedure SetListType( _Type: List_View_Type ); virtual;
                    Function ListType: List_View_Type; {const}
                    Function ItemAt( Index: Int32 ): PBListItem; {const}
                    Function IndexOf( Point: BPoint ): Int32; {const}
                    Function IndexOf( Var Item: BListItem ): Int32; {const}
                    Function FirstItem: PBListItem; {const}
                    Function LastItem: PBListItem; {const}
                    Function HasItem( Var Item: BListItem ): Bool; {const}
                    Function CountItems: Int32; {const}
                    Procedure MakeEmtpy; virtual;
                    Function IsEmpty: Bool; {const}
                    Procedure DoForEach( Data: DoForFunction2 );
                    Procedure DoForEach( Data: DoForFunction2; Data2: Pointer );
                    Function Items: PPBListItem; {const}
                    Procedure InvalidateItem( Index: Int32 );
                    Procedure ScrollToSelection;
                    Procedure Select( Index: Int32; Extend: {=false} Bool );
                    Procedure Select( From, _To: Int32; Extend: {=false} Bool );
                    Function IsItemSelected( Index: Int32 ): Bool; {const}
                    Function CurrentSelection( Index: {=0} Int32 ): Int32; {const}
                    Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                    Procedure DeselectAll;
                    Procedure DeselectExcept( Except_From, Except_To: Int32 );
                    Procedure Deselect( Index: Int32 );
                    Procedure SelectionChanged; virtual;
                    Procedure SortItems( Cmp: SortFunction );
                   { These function bottlenect through DoMiscellaneous }
                    Function SwapItems( A, B: Int32 ): Bool;
                    Function MoveItem( From, _To: Int32 ): Bool;
                    Function ReplaceItem( Index: Int32; Var Item: BListItem ): Bool;
                    Procedure AttachedToWindow; virtual;
                    Procedure FrameMoved( New_Position: BPoint ); virtual;
                    Function ItemFrame( Index: Int32 ): BRect;
                    Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PChar ): PBHandler; virtual;
                    Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                    Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                    Procedure WindowActivated( State: Bool ); virtual;
                    Procedure MouseUp( Pt: BPoint ); virtual;
                    Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                    Procedure DetachedFromWindow; virtual;
                    Function InitiateDrag( Pt: BPoint; ItemIndex: Int32; InitialySelected: Bool ): Bool; virtual;
                    Procedure ResizeToPreferred; virtual;
                    Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                    Procedure AllAttached; virtual;
                    Procedure AllDetached; virtual;
                   protected
                    Function DoMiscellaneous( Code: MiscCode; Var Data: MiscData ): Bool; virtual;
                   private
                   { friend class BOutlineListView }
                    Procedure _ReservedListView2; virtual;
                    Procedure _ReservedListView3; virtual;
                    Procedure _ReservedListView4; virtual;
                   { BListView &operator=(const BListView &) }
                    Procedure InitObject( _Type: List_View_Type );
                    Procedure FixupScrollBar;
                    Procedure InvalidateFrom( Index: Int32 );
                    Function PostMsg( Var Msg: BMessage ): Status_T;
                    Procedure FontChanged;
                    Function RangeCheck( Index: Int32 ): Int32;
                    Function _Select( Index: Int32; Extend: Bool ): Bool;
                    Function _Select( From, _To: Int32; Extend: Bool ): Bool;
                    Function _Deselect( Index: Int32 ): Bool;
                    Procedure Deselect( From, _To: Int32 );
                    Function _DeselectAll( Except_From, Except_To: Int32 ): Bool;
                    Procedure PerformDelayedSelect;
                    Function TryInitiateDrag( Where: BPoint ): Bool;
                    Function CalcFirstSelected( After: Int32 ): Int32;
                    Function CalcLastSelected( Before: Int32 ): Int32;
                    Procedure DrawItem( Var Item: BListItem; ItemRect: BRect; Complete: {=false} Bool ); virtual;
                    Function DoSwapItems( A, B: Int32 ): Bool;
                    Function DoMoveItem( From, _To: Int32 ): Bool;
                    Function DoReplaceItem( Index: Int32; Var Item: BListItem ): Bool;
                    Procedure RescanSelection( From, _To: Int32 );
                    Procedure DoMouseUp( Where: BPoint );
                    Procedure DoMouseMoved( Where: BPoint );
                   private
                    fList: BList;
                    fListType: List_View_Type;
                    fFirstSelected,
                    fLastSelected,
                    fAnchorIndex: Int32;
                    fWidth: Float;
                    fSelectMessage: PBMessage;
                    fScrollView: PBScrollView;
                    fTrack: PTrack_Data;
                    _Reserved_BListView: packed array [ 1 .. 3 ] of UInt32;
                  End;

{-----------------------------------------------------}
{ MultiChannelControl.h - Copyright 1998-1999, Be Inc }
{-----------------------------------------------------}

    Type
      BMultiChannelControl = Class( BControl )
                              public
                               Constructor BMultiChannelControl( _Frame: BRect; _Name, NewLabel: PString; Var Model: BMessage; Channel_Count: {=1} Int32; Resize, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw} UInt32 );
                               Constructor BMultiChannelControl( Var From: BMessage );
                               Destructor finishBMultiChannelControl; virtual;
                               Function Archive( Var Into: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                               Procedure Draw( Area: BRect ); virtual; {=0}
                               Procedure MouseDown( Where: BPoint ); virtual; {=0}
                               Procedure KeyDown( Bytes: PChar; Size: Int32 ); virtual; {=0}
                               Procedure FrameResized( Width, Height: Float ); virtual;
                               Procedure SetFont( Const Font: BFont; Mask: {=B_Font_All} UInt32 ); virtual;
                               Procedure AttachedToWindow; virtual;
                               Procedure DetachedFromWindow; virtual;
                               Procedure ResizeToPreferred; virtual;
                               Procedure GetPreferredSize( Var Width, Height: Float ); virtual; {=0}
                               Procedure MessageReceived( Var _Message: BMessage ); virtual;
                               Procedure SetValue( NewValue: Int32 ); virtual; { channel determined by SetValueChannel}
                               Function SetCurrentChannel( Channel: Int32 ): Status_T; virtual;
                               Function CurrentChannel: Int32; {const}
                               Function CountChannels: Int32; virtual; {const}
                               Function MaxChannelCount: Int32; virtual; {const = 0}
                               Function SetChannelCount( Channel_Count: Int32 ): Status_T; virtual;
                               Function ValueFor( Channel: Int32 ): Int32; {const}
                               Function GetValues( Var Out_Values: Int32; From_Channel, Channel_Count: Int32 ): Int32; virtual; {const}
                               Function SetValueFor( Channel, NewValue: Int32 ): Status_T;
                               Function SetValues( From_Channel, Channel_Count: Int32; Const In_Values: Int32 ): Status_T; virtual;
                               Function SetAllValues( Values: Int32 ): Status_T;
                               Function SetLimitsFor( Channel, Minimum, Maximum: Int32 ): Status_T;
                               Function GetLimitsFor( Channel: Int32; Var Minimum, Maximim: Int32 ): Status_T; {const}
                               Function SetLimits( From_Channel, Channel_Count: Int32; Const Minimum, Maximum: Int32 ): Status_T; virtual;
                               Function GetLimits( From_Channel, Channel_Count: Int32; Var Minimum, Maximum: Int32 ): Status_T; virtual; {const}
                               Function SetAllLimits( Minimum, Maximum: Int32 ): Status_T;
                               Function SetLimitLabels( Min_Label, Max_Label: PString ): Status_T; virtual;
                               Function MinLimitLabel: PString; {const}
                               Function MaxLimitLabel: PString; {const}
                              private
                               Constructor BMultiChannelControl( Const Data: BMultiChannelControl ); {unimplemented}
                              { BMultiChannelControl & operator=( const BMultiChannelControl &) } {unimplemented}
                               Function _Reserved_MultiChannelControl_0{void *,...}: Status_T; virtual;
                               Function _Reserved_MultiChannelControl_1{void *,...}: Status_T; virtual;
                               Function _Reserved_MultiChannelControl_2{void *,...}: Status_T; virtual;
                               Function _Reserved_MultiChannelControl_3{void *,...}: Status_T; virtual;
                               Function _Reserved_MultiChannelControl_4{void *,...}: Status_T; virtual;
                               Function _Reserved_MultiChannelControl_5{void *,...}: Status_T; virtual;
                               Function _Reserved_MultiChannelControl_6{void *,...}: Status_T; virtual;
                               Function _Reserved_MultiChannelControl_7{void *,...}: Status_T; virtual;
                              protected
                               Function MinLimitList: PInt32; {const} {inline}
                               Function MaxLimitList: PInt32; {const} {inline}
                               Function ValueList: PInt32; {const} {inline}
                              private
                               _M_Channel_Count,
                               _M_Value_Channel: Int32;
                               _M_Channel_Min,
                               _M_Channel_Max,
                               _M_Channel_Val: PInt32;
                               _M_Min_Label,
                               _M_Max_Label: PString;
                               _Reserved_B_MultiChannelControl: packed array [ 1 .. 16 ] of UInt32;
                             End;

{-----------------------------------------------}
{ OptionControl.h - Copyright 1997-1999, Be Inc }
{-----------------------------------------------}

    Const
     {enum}
      B_Option_Control_Value = '_BMV';

    Type
      BOptionControl = Class( BControl )
                        public
                         Constructor BOptionControl( _Frame: BRect; _Name, NewLabel: PString; Resize, {=B_Follow_Left or B_Follow_Top} Flags_: {=B_Will_Draw} UInt32 );
                         Destructor finishBOptionControl; virtual;
                         Procedure MessageReceived( Var _Message: BMessage ); virtual;
                         Function AddOption( Name_: PString; Value_: Int32 ): Status_T;
                         Function GetOptionAt( Index: Int32; Var Out_Name: PString; Var Out_Value: Int32 ): Bool; virtual; {=0}
                         Procedure RemoveOptionAt( Index: Int32 ); virtual; {=0}
                         Function CountOptions: Int32; virtual; {const=0}
                         Function AddOptionAt( Name_: PString; Value_, Index: Int32 ): Status_T; virtual; {=0}
                         Function SelectedOption( Const Name_: PString; Var Value_: {=0} Int32 ): Int32; virtual; {const=0} {index >= 0 returned directly}
                         Function SelectOptionFor( Value_: Int32 ): Status_T; virtual;
                         Function SelectOptionFor( Name_: PString ): Status_T; virtual;
                        protected
                         Function MakeValueMessage( _Value: Int32 ): PBMessage;
                        private
                         Constructor BOptionControl; {private unimplemented}
                         Constructor BOptionControl( Const Clone: BOptionControl );
                        { BOptionControl & operator=(const BOptionControl & clone); }
                        { Mmmh, stuffing! } {ha, ha}
                         Function _Reserved_OptionControl_0{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_1{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_2{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_3{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_4{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_5{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_6{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_7{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_8{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_9{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_10{void *, ...}: Status_T; virtual;
                         Function _Reserved_OptionControl_11{void *, ...}: Status_T; virtual;
                        private
                         _Reserved_Selection_Control_: packed array [ 1 .. 8 ] of UInt32;
                       End;

{---------------------------------------------}
{ OptionPopUp.h - Copyright 1997-1999, Be Inc }
{---------------------------------------------}

    Type
      PBMenuField = ^BMenuField;
      BOptionPopUp = Class( BOptionControl )
                      public
                       Constructor BOptionPopUp( _Frame: BRect; _Name, Label_: PString; Var _Message: BMessage; Resize, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw} UInt32 );
                       Constructor BOptionPopUp( _Frame: BRect; _Name, Label_: PString; Var _Message: BMessage; Fixed: Bool; Resize, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw} UInt32 );
                       Destructor finishBOptionPopUp;
                       Function MenuField: PBMenuField;
                       Function GetOptionAt( Index: Int32; Var Out_Name: PString; Var Out_Value: Int32 ): Bool; virtual;
                       Procedure RemoveOptionAt( Index: Int32 ); virtual;
                       Function CountOptions: Int32; virtual; {const}
                       Function AddIptionAt( _Name: PString; _Value, Index: Int32 ): Status_T; virtual;
                       Procedure AllAttached; virtual;
                       Procedure MessageReceived( Var _Message: BMessage ); virtual;
                       Procedure SetLabel( Text: PString ); virtual;
                       Procedure SetValue( _Value: Int32 ); virtual;
                       Procedure SetEnabled( _on: Bool ); virtual;
                       Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                       Procedure ResizeToPreferred; virtual;
                       Function SelectedOption( Var OutName: {=0} PString; Var OutValue: {=0} Int32 ): Int32; virtual; {const}
                      private
                       Constructor BOptionPopUp; {unimplmented}
                       Constructor BOptionPopUp( Const Clone: BOptionPopUp );
                      { BOptionPopUp & operator=( const BOptionPopUp & clone) }
                      { Mmmh, stuffing! } {ha, ha}
                       Function _Reserved_OptionControl_0{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionControl_1{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionControl_2{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionControl_3{void *, ...}: Status_T; virtual;
                      { Mmmh, stuffing! } {ha, ha, ha}
                       Function _Reserved_OptionPopUp_0{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionPopUp_1{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionPopUp_2{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionPopUp_3{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionPopUp_4{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionPopUp_5{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionPopUp_6{void *, ...}: Status_T; virtual;
                       Function _Reserved_OptionPopUp_7{void *, ...}: Status_T; virtual;
                      private
                       _mFiled: PBMenuField;
                       _Reserved_Menu_Control_: packed array [ 1 .. 8 ] of UInt32;
                     End;

{-------------------------------------------------}
{ OutlineListView.h - Copyright 1997-1998, Be Inc }
{-------------------------------------------------}

    Type
      DoForFunction3 = Function( Var Data: BListItem; Var Data2 ): Bool;
      CompareFunctionType = Function( Const Data1, Data2: BListItem ): Integer;
      EachFunctionType = Function( Var Data: BListItem; Var Data2 ): PBListItem;
      BOutlineListView = Class( BListView )
                          public
                           Constructor BOutlineListView( _Frame: BRect; _Name: PSTring; _Type: {=B_Single_Selection_List} List_View_Type; ResizeMask, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw or B_Frame_Events or B_Navigable } UInt32 );
                           Constructor BOutlineListView( Var Data: BMessage );
                           Destructor finishBOutLineListView; virtual;
                           Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                           Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                           Procedure MouseDown( Where: BPoint ); virtual;
                           Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                           Procedure FrameMoved( New_Position: BPoint ); virtual;
                           Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                           Procedure MouseUp( Where: BPoint ); virtual;
                           Function AddUnder( Var Item, UnderItem: BListItem ): Bool; virtual;
                           Function AddItem( Var Item: BListItem ): Bool; virtual;
                           Function AddItem( Var Item: BListItem; FullListIndex: Int32 ): Bool; virtual;
                           Function AddList( Var NewItems: BList ): Bool; virtual;
                           Function AddList( Var NewItems: BList; FullListIndex: Int32 ): Bool; virtual;
                           Function RemoveItem( Var Item: BListItem ): Bool; virtual;
                           Function RemoveItem( FullListIndex: Int32 ): PBListItem; virtual;
                           Function RemoveItems( FullListIndex: Int32; Count: Int32 ): Bool; virtual;
                          { The following calls operator on the full outlinelist }
                           Function FullListItemAt( FullListIndex: Int32 ): PBListItem; {const}
                           Function FullListIndexOf( Point: BPoint ): Int32; {const}
                           Function FullListIndexOf( Var Item: BListItem ): Int32; {const}
                           Function FullListFirstItem: PBListItem; {const}
                           Function FullListLastItem: PBListItem; {const}
                           Function FullListHasItem( Var Item: BListItem ): Bool; {const}
                           Function FullListCountItems: Int32; {const}
                           Function FullListCurrentSelection( Index: {=0} Int32 ): Int32; {const}
                           Procedure MakeEmpty; virtual;
                           Function FullListIsEmpty: Bool; {const}
                           Procedure FullListDoForEach( Data: DoForFunction2 );
                           Procedure FullListDoForEach( Data: DoForFunction3; Var Data2 );
                           Function SuperItem( Const Item: BListItem ): PBListItem;
                           Procedure Expand( Var Item: BListItem );
                           Procedure Collapse( Var Item: BListItem );
                           Function IsExpanded( FullListIndex: Int32 ): Bool;
                           Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                           Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                           Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                           Procedure ResizeToPreferred; virtual;
                           Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                           Procedure MakeFocus( State: {=true} Bool ); virtual;
                           Procedure AllAttached; virtual;
                           Procedure AllDetached; virtual;
                           Procedure DetachedFromWindow; virtual;
                           Procedure FullListSortItems( My_Function: CompareFunctionType );
                           Procedure SortItemsUnder( Var UnderItem: BListItem; OneLevelOnly: Bool; My_Function: CompareFunctionType );
                           Function CountItemsUnder( Var Under: BListItem; OneLevelOnly: Bool ): Int32; {const}
                           Function EachItemUnder( Var UnderItem: BListItem; OneLevelOnly: Bool; EachFunc: EachFunctionType; Var Data ): PBListItem;
                           Function ItemUnderAt( Var UnderItem: BListItem; OneLevelOnly: Bool; Index: Int32 ): PBListItem; {const}
                          protected
                           Function DoMiscellaneous( Code: MiscCode; Var Data: MiscData ): Bool; virtual;
                           Procedure MessageReceived( Var Msg: BMessage ); virtual;
                          private
                           Procedure _ReservedOutlineListView1; virtual;
                           Procedure _ReservedOutlineListView2; virtual;
                           Procedure _ReservedOutlineListView3; virtual;
                           Procedure _ReservedOutlineListView4; virtual;
                          { _inherited: BListView }
                           Function FullListIndex( Index: Int32 ): Int32; {const}
                           Function ListViewIndex( Index: Int32 ): Int32; {const}
                          {$IfNDef _PR3_Compatible_}
                          protected
                          {$EndIf}
                           Procedure ExpandOrCollapse( Var UnderItem: BListItem; Expand_: Bool ); virtual;
                          private
                           Function LatchRect( ItemRect: BRect; Level: Int32 ): BRect; virtual; {const}
                           Procedure DrawLatch( ItemRect: BRect; Level: Int32; Collapsed, HighLighted, MisTracked: Bool ); virtual;
                           Procedure DrawItem( Var I: BListItem; cRect: BRect; Complete: {=false} Bool ); virtual;
                           Function RemoveCommon( _FullListIndex: Int32 ): PBListItem;
                           Function RemoveOne( _FullListIndex: Int32 ): PBListItem;
                           Procedure TrackInLatchItem( Var Data ); {static}
                           Procedure TrackOutLatchItem( Var Data ); {static}
                           Function OutlineSwapItems( A, B: Int32 ): Bool;
                           Function OutlineMoveItem( From, _to_: Int32 ): Bool;
                           Function OutlineReplaceItem( Index: Int32; Var Item: BListItem ): Bool;
                           Procedure CommonMoveItems( From, Count, _to_: Int32 );
                           Function SuperItemForIndex( _FullListIndex, Level: Int32 ): PBListItem;
                           Function FindPreviousVisibleIndex( _FullListIndex: Int32 ): Int32;
                          private
                           fullList: BList;
                           _Reserved_BOutlineListView: packed array [ 1 .. 2 ] of UInt32;
                         End;

{-----------------------------------------------}
{ PictureButton.h - Copyright 1994-1998, Be Inc }
{-----------------------------------------------}

    Const
     {enum}
      B_One_State_Button = 0; {?unspecified} {temp}
      B_Two_State_Button = Succ( B_One_State_Button );

    Type
      BPictureButton = Class( BControl )
                        public
                         Constructor BPictureButton( _Frame: BRect; Name_: PString; Var Off, _On: BPicture; Var _Message: BMessage; Behavior, {=B_One_State_Button} ResizeMask, {=B_Follow_Left or B_Follow_Top}
                                                     Flgs: {=B_Will_Draw or B_Navigable} UInt32 );
                         Destructor finishBPictureButton; virtual;
                         Constructor BPictureButton( Var Data: BMessage );
                         Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                         Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                         Procedure Draw( UpdateRect: BRect ); virtual;
                         Procedure MouseDown( Where: BPoint ); virtual;
                         Procedure KeyDown( Bytes: PChar; NumBytes: Int32 ); virtual;
                         Procedure SetEnabledOn( Var _On: BPicture ); virtual;
                         Procedure SetEnabledOff( Var Off: BPicture ); virtual;
                         Procedure SetDisabledOn( Var _On: BPicture ); virtual;
                         Procedure SetDisabledOff( Var Off: BPicture ); virtual;
                         Function EnabledOn: PBPicture; {const}
                         Function EnabledOff: PBPicture; {const}
                         Function DisabledOn: PBPicture; {const}
                         Function DisabledOff: PBPicture; {const}
                         Procedure SetBehavior( Behavior: UInt32 ); virtual;
                         Function Behavior: UInt32; {const}
                         Procedure MessageReceived( Var Msg: BMessage ); virtual;
                         Procedure MouseUp( Pt: BPoint ); virtual;
                         Procedure WindowActivated( State: Bool ); virtual;
                         Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                         Procedure AttachedToWindow; virtual;
                         Procedure DetachedFromWindow; virtual;
                         Procedure SetValue( NewValue: Int32 ); virtual;
                         Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                         Procedure FrameMoved( New_Position: BPoint ); virtual;
                         Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                         Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                         Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                         Procedure ResizeToPreferred; virtual;
                         Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                         Procedure MakeFocus( State: {=true} Bool ); virtual;
                         Procedure AllAttached; virtual;
                         Procedure AllDetached; virtual;
                        {reserved}
                         Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                        private
                         Procedure _ReservedPictureButton1; virtual;
                         Procedure _ReservedPictureButton2; virtual;
                         Procedure _ReservedPictureButton3; virtual;
                        { BPictureButton &operator=(const BPictureButton &) }
                         Procedure Redraw;
                         Procedure InitData;
                        private
                         fEnabledOff,
                         fEnabledOn,
                         fDisabledOff,
                         fDisabledOn: PBPicture;
                         fOutlined: Bool;
                         fBehavior: UInt32;
                         _Reserved_BPictureButton: packed array [ 1 .. 4 ] of UInt32;
                       End;

{-------------------------------------------}
{ PopUpMenu.h - Copyright 1994-1998, Be Inc }
{-------------------------------------------}

    Type
      BPopUpMenu = Class( BMenu )
                    public
                     Constructor BPopUpMenu( Title: PString; RadioMode, {=true} AutoRename: {=true} Bool; _LayOut: {=B_Items_In_Column} Menu_Layout );
                     Constructor BPopUpMenu( Var Data: BMessage );
                     Destructor finishBPopUpMenu; virtual;
                     Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                     Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                     Function Go( Where: BPoint; Delivers_Message, {=false} Open_Anyway, {=false} Async: {=false} Bool ): PBMenuItem;
                     Function Go( Where: BPoint; Delivers_Message, {=false} Open_Anyway: {=false} Bool; Click_To_Open: BRect; Async: {=false} Bool ): PBMenuItem;
                     Procedure MessageReceived( Var Msg: BMessage ); virtual;
                     Procedure MouseDown( Pt: BPoint ); virtual;
                     Procedure MouseUp( Pt: BPoint ); virtual;
                     Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                     Procedure AttachedToWindow; virtual;
                     Procedure DetachedFromWindow; virtual;
                     Procedure FrameMoved( New_Position: BPoint ); virtual;
                     Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                     Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                     Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                     Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                     Procedure ResizeToPreferred; virtual;
                     Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                     Procedure MakeFocus( _State: {=true} Bool ); virtual;
                     Procedure AllAttached; virtual;
                     Procedure AllDetached; virtual;
                     Procedure SetAsyncAutoDestruct( _State: Bool );
                     Function AsyncAutoDestruct: Bool; {const}
                    protected
                     Function ScreenLocation: BPoint; virtual;
                     Procedure _ReservedPopUpMenu1; virtual;
                     Procedure _ReservedPopUpMenu2; virtual;
                     Procedure _ReservedPopUpMenu3; virtual;
                    { BPopUpMenu &operator=(const BPopUpMenu &) }
                    private
                     Function _Go( Where: BPoint; AutoInvoke, Start_Opened: Bool; Var Special_Rect: BRect; Async: Bool ): PBMenuItem;
                     Function Entry( Var Data ): Int32; {static}
                     Function Start_Track( Where: BPoint; AutoInvoke, Start_Opened: Bool; Var Special_Rect: BRect ): PBMenuItem;
                    private
                     fWhere: BPoint;
                     fUseWhere,
                     fAutoDestruct,
                     _fUnusedBool1,
                     _fUnusedBool2: Bool;
                     fTrackThread: Thread_Id;
                     _Reserved_BPopUpMenu: packed array [ 1 .. 3 ] of UInt32;
                   End;

{------------------------------------------}
{ PrintJob.h - Copyright 1996-1998, Be Inc }
{------------------------------------------}

    Const
     {enum}    { - returned by PrinterType }
      B_BW_Printer = 0;
      B_Color_Printer = 1;

    Type
      Print_File_Header = packed Record
                                   Version,
                                   Page_Count: Int32;
                                   First_Page: Off_T;
                                   _Reserved_3_,
                                   _Reserved_4_,
                                   _Reserved_5_: Int32;
                                 End;
     { _Page_Header_ = structure}
      P_Page_Header_ = Pointer; {^_Page_Header_ }
      BPrintJob = Class
                   public
                    Constructor BPrintJob( Job_Name: PString );
                    Destructor finishBPrintJob; virtual;
                    Procedure BeginJob;
                    Procedure CommitJob;
                    Function ConfigJob: Status_T;
                    Procedure CancelJob;
                    Function ConfigPage: Status_T;
                    Procedure SpoolPage;
                    Function CanContinue: Bool;
                    Procedure DrawView( Var A_View: BView; A_Rect: BRect; Where: BPoint ); virtual;
                    Function Settings: PBMessage;
                    Procedure SetSettings( Var A_Msg: BMessage );
                    Function IsSettingsMessageValie( Var A_Msg: BMessage ): Bool; {const}
                    Function PaperRect: BRect;
                    Function PrintableRect: BRect;
                    Procedure GetResolution( Var XDPI, YDPI: Int32 );
                    Function FirstPage: Int32;
                    Function LastPage: Int32;
                    Function PrinterType( Var Data {=null} ): Int32; {const}
                   private
                    Procedure _ReservedPrintJob1; virtual;
                    Procedure _ReservedPrintJob2; virtual;
                    Procedure _ReservedPrintJob3; virtual;
                    Procedure _ReservedPrintJob4; virtual;
                    Constructor BPrintJob( Const Data: BPrintJob );
                   { BPrintJob &operator=(const BPrintJob &) }
                    Procedure RecurseView( Var V: BView; Origin: BPoint; Var P: BPicture; R: BRect; Stage: Int32 );
                    Procedure MangleName( FileName: PString );
                    Procedure HandlePageSetup( Var Setup: BMessage );
                    Function HandlePrintSetup( Var Setup: BMessage ): Bool;
                    Procedure NewPage;
                    Procedure EndLastPage;
                    Procedure AddSetupSpec;
                    Procedure AddPicture( Var Picture: BPicture; Var Rect: BRect; Where: BPoint );
                    Function GetCurrentPrinterName: PString; {const}
                    Procedure LoadDefaultSettings;
                   private
                    Print_Job_Name: PString;
                    Page_Number: Int32;
                    SpoolFile: PBFile;
                    Current_Header: Print_File_Header;
                    Paper_Size,
                    Usable_Size: BRect;
                    Pr_Error: Integer;
                    Spool_File_Name: packed array [ 1 .. 256 ] of Char;
                    Setup_Msg,
                    Default_Setup_Msg: PBMessage;
                    Stop_The_Show: Char;
                    First_Page,
                    Last_Page: Int32;
                    V_XRes,
                    V_YRes: Int16;
                    M_CurPageHeader: P_Page_Header_;
                    M_CurPageHeaderOffset: Off_T;
                    _Reserved_BPrintJob: packed array [ 1 .. 2 ] of UInt32;
                  End;

{---------------------------------------------}
{ RadioButton.h - Copyright 1992-1998, Be Inc }
{---------------------------------------------}

    Type
      BRadioButton = Class( BControl )
                      public
                       Constructor BRadioButton( Frame_: BRect; _Name, Label_: PString; Var _Message: BMessage; ResizeMask, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw or B_Navigable} UInt32 );
                       Constructor BRadioButton( Var Data: BMessage );
                       Destructor finishBRadioButton; virtual;
                       Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                       Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                       Procedure Draw( UpdateRect: BRect ); virtual;
                       Procedure MouseDown( Where: BPoint ); virtual;
                       Procedure AttachedToWindow; virtual;
                       Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                       Procedure SetValue( NewValue: Int32 ); virtual;
                       Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                       Procedure ResizeToPrerred; virtual;
                       Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                       Procedure MessageReceived( Var Msg: BMessage ); virtual;
                       Procedure WindowActivated( State: Bool ); virtual;
                       Procedure MouseUp( Pt: BPoint ); virtual;
                       Procedure MouseMoved( Pt: BPoint; Code: UInt32; Var Msg: BMessage ); virtual;
                       Procedure DetachedFromWindow; virtual;
                       Procedure FrameMoved( New_Position: BPoint ); virtual;
                       Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                       Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                       Procedure MakeFocus( State: {=true} Bool ); virtual;
                       Procedure AllAttached; virtual;
                       Procedure AllDetached; virtual;
                       Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                      {reserved}
                       Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                      private
                      { friend status_t _init_interface_kit_() }
                       Procedure _ReservedRadioButton1; virtual;
                       Procedure _ReservedRadioButton2; virtual;
                      { BRadioButton &operator=(const BRadioButton &) }
                      private
                       sBitmaps: packed array [ 1 .. 2, 1 .. 3 ] of PBBitmap; {static}
                       fOutlined: Bool;
                       _Reserved_BRadioButton: packed array [ 1 .. 2 ] of UInt32;
                     End;

{--------------------------------------------}
{ Accelerant.h - Copyright 1993-1998, Be Inc }
{--------------------------------------------}

    Const
      B_Accelerant_Entry_Point = 'get_accelerant_hook';
      B_Accelerant_Version = 1;
     {enum}
      B_Init_Accelerant = 0;
      B_Accelerant_Clone_Info_Size = 1;
      B_Get_Accelerant_Clone_Info = 2;
      B_Clone_Accelerant = 3;
      B_Uninit_Accelerant = 4;
      B_Get_Accelerant_Device_Info = 5;
      B_Accelerant_Retrace_Semaphore = 6;
      B_Accelerant_Mode_Count = $100;
      B_Get_Mode_List = Succ( B_Accelerant_Mode_Count );
      B_Propose_Display_Mode = Succ( B_Get_Mode_List );
      B_Set_Display_Mode = Succ( B_Propose_Display_Mode );
      B_Get_Display_Mode = Succ( B_Set_Display_Mode );
      B_Get_Frame_Buffer_Config = Succ( B_Get_Display_Mode );
      B_Get_Pixel_Clock_Limits = Succ( B_Get_Frame_Buffer_Config );
      B_Get_Timing_Constraints = Succ( B_Get_Pixel_Clock_Limits );
      B_Move_Display = Succ( B_Get_Timing_Constraints );
      B_Set_Indexed_Colors = Succ( B_Move_Display );
      B_DPMS_Capabilities = Succ( B_Set_Indexed_Colors );
      B_DPMS_Mode = Succ( B_DPMS_Capabilities );
      B_Set_DPMS_Mode = Succ( B_DPMS_Mode );
      B_Move_Cursor = $200;
      B_Set_Cursor_Shape = Succ( B_Move_Cursor );
      B_Show_Cursor = Succ( B_Set_Cursor_Shape );
      B_Accelerant_Engine_Count = $300;
      B_Acquire_Engine = Succ( B_Accelerant_Engine_Count );
      B_Release_Engine = Succ( B_Acquire_Engine );
      B_Wait_Engine_Idle = Succ( B_Release_Engine );
      B_Get_Sync_Token = Succ( B_Wait_Engine_Idle );
      B_Sync_To_Token = Succ( B_Get_Sync_Token );
      B_Screen_To_Screen_Blit = $400;
      B_Fill_Rectangle = Succ( B_Screen_To_Screen_Blit );
      B_Invert_Rectangle = Succ( B_Fill_Rectangle );
      B_Fill_Span = Succ( B_Invert_Rectangle );
      B_Screen_To_Screen_Transparent_Blit = Succ( B_Fill_Span );
      B_Screen_To_Screen_Scaled_Filtered_Blit = Succ( B_Screen_To_Screen_Transparent_Blit );
      B_Accelerant_Private_Start: LongInt = $80000000;
     {enum mode flags}
      B_Scroll = 1 shl 0;
      B_8_Bit_DAC = 1 shl 1;
      B_Hardware_Cursor = 1 shl 2;
      B_Parallel_Access = 1 shl 3;
      B_DPMS = 1 shl 4;
      B_IO_FB_NA = 1 shl 5;
     {enum power saver flags}
      B_DPMS_On = 1 shl 0;
      B_DPMS_Stand_By = 1 shl 1;
      B_DPMS_Suspend = 1 shl 2;
      B_DPMS_Off = 1 shl 3;
     {enum timing flags}
      B_Blank_Pedestal = 1 shl 27;
      B_Timing_Interlaced = 1 shl 28;
      B_Positive_HSync = 1 shl 29;
      B_Positive_VSync = 1 shl 30;
      B_Sync_On_Green = 1 shl 31;
     {enum engine capabilities}
      B_2D_Acceleration = 1 shl 0;
      B_3D_Acceleration = 1 shl 1;

    Type
      GetAccelerantHook = Function( Data1: UInt32; Var Data2 ): Pointer;
    { _EXPORT void *  get_accelerant_hook(uint32 feature, void *data) }
      Accelerant_Device_Info = packed Record
                                        Version: UInt32;
                                        Name,
                                        ChipSet,
                                        Serial_No: packed array [ 1 .. 32 ] of Char;
                                        Memory,
                                        Dac_Speed: UInt32;
                                      End;
      Display_Timing = packed Record
                                Pixel_Count: UInt32;
                                H_Display,
                                H_Sync_Start,
                                H_Sync_End,
                                H_Total,
                                V_Display,
                                V_Sync_Start,
                                V_Sync_End,
                                V_Total: UInt16;
                                Flags: UInt32;
                              End;
      Display_Mode = packed Record
                              Timing: Display_Timing;
                              Space: UInt32;
                              Virtual_Width,
                              Virtual_Height,
                              H_Display_Start,
                              V_Display_Start: UInt16;
                              Flags: UInt32;
                            End;
      Frame_Buffer_Config = packed Record
                                     Frame_Buffer,
                                     Frame_Buffer_DMA: Pointer;
                                     Bytes_Per_Row: UInt32;
                                   End;
      Display_Timing_Constraints = packed Record
                                            H_Res,
                                            H_Sync_Min,
                                            H_Sync_Max,
                                            H_Blank_Min,
                                            H_Blank_Max,
                                            V_Rec,
                                            V_Sync_Min,
                                            V_Sync_Max,
                                            V_Blank_Min,
                                            V_Blank_Max: UInt16;
                                          End;
      Blit_Params = packed Record
                             Src_Left,
                             Src_Top,
                             Dest_Left,
                             Dest_Top,
                             Width,
                             Height: UInt16;
                           End;
      Scaled_Blit_Params = packed Record
                                    Src_Left,
                                    Src_Top,
                                    Src_Width,
                                    Src_Height,
                                    Dest_Left,
                                    Dest_Top,
                                    Dest_Width,
                                    Dest_Height: UInt16;
                                  End;
      Fill_Rect_Params = packed Record
                                  Left,
                                  Top,
                                  Right,
                                  Bottom: UInt16;
                                End;
      Engine_Token = packed Record
                              Engine_Id,
                              Copability_Mask: UInt32;
                              Opaque: Pointer;
                            End;
      Sync_Token = packed Record
                            Counter: Int64; {UInt64}
                            Engine_Id: UInt32;
                            Opaque: packed array [ 1 .. 12 ] of Char;
                          End;
      PEngine_Token = ^Engine_Token;
      { Masks for color info }
      { B_CMAP8    - $ff }
      { B_RGB15/16 - $ffff }
      { B_RGB24    - $ffffff }
      { B_RGB32    - $ffffffff }
      Init_Accelerant = Function( Fd: Integer ): Status_T;
      Accelerant_Clone_Info_Size = Function: sSize_T;
      Get_Accelerant_Clone_Info = Procedure( Var Data );
      Clone_Accelerant = Function( Var Data ): Status_T;
      Uninit_Accelerant = Procedure;
      Get_Accelerant_Devices_Info = Function( Var ADI: Accelerant_Device_Info ): Status_T;
      Accelerant_Mode_Count = Function: UInt32;
      Get_Mode_List = Function( Var Data: Display_Mode ): Status_T;
      Propose_Display_Mode = Function( Var Target, Low, High: Display_Mode ): Status_T;
      Set_Display_Mode = Function( Var Mode_To_Set: Display_Mode ): Status_T;
      Get_Display_Mode = Function( Var Current_Mode: Display_Mode ): Status_T;
      Get_Frame_Buffer_Config = Function( Var A_Frame_Buffer: Frame_Buffer_Config ): Status_T;
      Get_Pixel_Clock_Limits = Function( Var Dm: Display_Mode; Var Low, Hight: UInt32 ): Status_T;
      Move_Display_Area = Function( H_Display_Start, V_Display_Start: UInt16 ): Status_T;
      Get_Timing_Constraints = Function( Var DTC: Display_Timing_Constraints ): Status_T;
      Set_Indexed_Colors = Procedure( Count: UInt32; First: UInt8; Var Color_Data: UInt8; Flags: UInt32 );
      DPMS_Capabilites = Function: UInt32;
      DPMS_Mode = Function: UInt32;
      Set_DPMS_Mode = Function( DPMS_Flags: UInt32 ): Status_T;
      Accelerant_Retrace_Semaphore = Function: Sem_Id;
      Set_Cursor_Shape = Function( Width, Height, Hot_X, Hot_Y: UInt16; Var And_Mask, XOrMask: UInt8 ): Status_T;
      Move_Cursor = Procedure( X, Y: UInt16 );
      Show_Cursor = Procedure( Is_Visible: Bool );
      Accelerant_Engine_Count = Function: UInt32;
      Acquire_Engine = Function( Capabilities, Max_Wait: UInt32; Var St: Sync_Token; Var Et: PEngine_Token ): Status_T;
      Release_Engine = Function( Var Et: Engine_Token; Var St: Sync_Token ): Status_T;
      Wait_Engine_Idle = Procedure;
      Get_Sync_Token = Function( Var Et: Engine_Token; Var St: Sync_Token ): Status_T;
      Sync_To_Token = Function( Var St: Sync_Token ): Status_T;
      Screen_To_Screen_Blit = Procedure( Var Et: Engine_Token; Var List: Blit_Params; Count: UInt32 );
      Fill_Rectangle = Procedure( Var Et: Engine_Token; Color: UInt32; Var List: Fill_Rect_Params; Count: UInt32 );
      Invert_Rectangle = Procedure( Var Et: Engine_Token; Var List: Fill_Rect_Params; Count: UInt32 );
      Screen_To_Screen_Transparent_Blit = Procedure( Var Et: Engine_Token; Transparent_Color: UInt32; Var List: Blit_Params; Count: UInt32 );
      Screen_To_Screen_Scaled_Filtered_Blit = Procedure( Var Et: Engine_Token; Var List: Scaled_Blit_Params; Count: UInt32 );
      Fill_Span = Procedure( Var Et: Engine_Token; Color: UInt32; Var List: UInt16; Count: UInt32 );
      { The uint16 *list points to a list of tripples:
                list[N+0]  Y co-ordinate of span
                list[N+1]  Left x co-ordinate of span
                list[N+2]  Right x co-ordinate of span
        where N is in the range 0 to count-1. }

{----------------------------------------}
{ Screen.h - Copyright 1993-1998, Be Inc }
{----------------------------------------}

    Type
      PColor_Map = ^Color_Map;
      PDisplay_Mode = ^Display_Mode;
      PBPrivateScreen = ^BPrivateScreen;
      BScreen = Class
                 public
                  Constructor BScreen( ID: {=B_Main_Screen_Id} Screen_Id );
                  Constructor BScreen( Var Win: BWindow );
                  Destructor finishBScreen;
                  Function IsValid: Bool;
                  Function SetToNext: Status_T;
                  Function ColorSpace: Color_Space;
                  Function Frame: BRect;
                  Function Id: Screen_Id;
                  Function WaitForRetrace: Status_T;
                  Function WaitForRetrace( TimeOut: BigTime_T ): Status_T;
                  Function IndexForColor( RGB: RGB_Color ): UInt8; {inline}
                  Function IndexForColor( R, G, B, A: {=255} UInt8 ): UInt8;
                  Function ColorForIndex( Const Index: UInt8 ): RGB_Color;
                  Function InvertIndex( Index: UInt8 ): UInt8;
                  Function ColorMap: PColor_Map; {const}
                  Function GetBitmap( Var Screen_Shot: PBBitmap; Draw_Cursor: {=true} Bool; Var Bound: {=null} BRect ): Status_T;
                  Function ReadBitmap( Var Buffer: BBitmap; Draw_Cursor: {=true} Bool; Var Bound: {=null} BRect ): Status_T;
                  Function DesktopColor: RGB_Color;
                  Function DesktopColor( Index: UInt32 ): RGB_Color;
                  Procedure SetDesktopColor( RGB: RGB_Color; Stick: {=true} Bool );
                  Procedure SetDesktopColor( RGB: RGB_Color; Index: UInt32; Stick: {=true} Bool );
                  Function ProposeMode( Var Target: Display_Mode; Const Low, High: Display_Mode ): Status_T;
                  Function GetModeList( Var Mode_List: PDisplay_Mode; Var Count: UInt32 ): Status_T;
                  Function GetMode( Var Mode: Display_Mode ): Status_T;
                  Function GetMode( Workspace: UInt32; Var Mode: Display_Mode ): Status_T;
                  Function SetMode( Var Mode: Display_Mode; MakeDefault: {=false} Bool ): Status_T;
                  Function SetMode( Workspace: UInt32; Var Mode: Display_Mode; MakeDefault: {=false} Bool ): Status_T;
                  Function GetDeviceInfo( Var ADI: Accelerant_Device_Info ): Status_T;
                  Function GetPixelClockLimits( Var Mode: Display_Mode; Var Low, Hight: UInt32 ): Status_T;
                  Function GetTimingConstraints( Var DTC: Display_Timing_Constraints ): Status_T;
                  Function SetDPMS( DPMS_State: UInt32 ): Status_T;
                  Function DPMSState: UInt32;
                  Function DPMSCapabilites: UInt32;
                  Function Private_Screen: PBPrivateScreen;
                 private
                  Function ProposeDisplayMode( Var Target: Display_Mode; Const Low, High: Display_Mode ): Status_T;
                 { BScreen &operator=(const BScreen &screen) }
                  Constructor BScreen( Const Screen: BScreen );
                  Function BaseAddress: Pointer;
                  Function BytesPerRow: UInt32;
                 private
                  Screen: PBPrivateScreen;
                End;

{----------------------------------------}
{ Slider.h - Copyright 1997-1998, Be Inc }
{----------------------------------------}

    Const
     {enum hash_mark_location}
      B_Hash_Marks_None = 0;
      B_Hash_Marks_Top = 1;
      B_Hash_Marks_Left = 1;
      B_Hash_Marks_Bottom = 2;
      B_Hash_Marks_Right = 2;
      B_Hash_Marks_Both = 3;
     {enum thumb_style}
      B_Block_Thumb = 0; {?unspecified} {temp}
      B_Triangle_Thumb = Succ( B_Block_Thumb );

    Type
      Hash_Mark_Location = LongInt; {enum}
      Thumb_Style = LongInt; {enum}
      BSlider = Class( BControl )
                 public
                  Constructor BSlider( _Frame: BRect; _Name, Label_: PString; Var _Message: BMessage; MinValue, MaxValue: Int32; ThumbType: {=B_Block_Thumb} Thumb_Style; ResizingMode_, {B_Follow_Left or B_Follow_Top}
                                       _Flags: {=B_Navigable or B_Will_Draw or B_Frame_Events} UInt32 );
                  Constructor BSlider( _Frame: BRect; _Name, Label_: PString; Var _Message: BMessage; MinValue, MaxValue: Int32; Posture: {=_B_Horizontal} Orientation; ThumbType: {=B_Block_Thumb} Thumb_Style;
                                       ResizingMode_, {B_Follow_Left or B_Follow_Top} _Flags: {=B_Navigable or B_Will_Draw or B_Frame_Events} UInt32 );
                  Destructor finishBSlider; virtual;
                  Constructor BSlider( Var Data: BMessage );
                  Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                  Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                  Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                  Procedure WindowActivated( State: Bool ); virtual;
                  Procedure AttachedToWindow; virtual;
                  Procedure AllAttached; virtual;
                  Procedure AllDetached; virtual;
                  Procedure DetachedFromWindow; virtual;
                  Procedure MessageReceived( Var Msg: BMessage ); virtual;
                  Procedure FrameMoved( New_Position: BPoint ); virtual;
                  Procedure FrameResized( W, H: Float ); virtual;
                  Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                  Procedure MouseDown( Pt: BPoint ); virtual;
                  Procedure MouseUp( Pt: BPoint ); virtual;
                  Procedure MouseMoved( Pt: BPoint; C: UInt32; Const Msg: BMessage ); virtual;
                  Procedure Pulse; virtual;
                  Procedure SetLabel( NewLabel: PString ); virtual;
                  Procedure SetLimitLabels( MinLabel, MaxLabel: PString ); virtual;
                  Function MinLimitLabel: PString; {const}
                  Function MaxLimitLabel: PString; {const}
                  Procedure SetValue( Data: Int32 ); virtual;
                  Function ValueForPoint( Data: BPoint ): Int32; virtual; {const}
                  Procedure SetPosition( Data: Float ); virtual;
                  Function Position: Float; {const}
                  Procedure SetEnabled( _On: Bool ); virtual;
                  Procedure GetLimits( Var Minimum, Maximum: Int32 );
                  Procedure Draw( Data: BRect ); virtual;
                  Procedure DrawSlider; virtual;
                  Procedure DrawBar; virtual;
                  Procedure DrawHashMarks; virtual;
                  Procedure DrawThumb; virtual;
                  Procedure DrawFocusMark; virtual;
                  Procedure DrawText; virtual;
                  Function UpdateText: PString; {const} virtual;
                  Function BarFrame: BRect; {const} virtual;
                  Function HashMarksFrame: BRect; {const} virtual;
                  Function ThumbFrame: BRect; {const} virtual;
                  Procedure SetFlags( NewFlags: UInt32 ); virtual;
                  Procedure SetResizingMode( Mode: UInt32 ); virtual;
                  Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                  Procedure ResizeToPreferred; virtual;
                  Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                  Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                  Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                  Procedure SetModificationMessage( Var _Message: BMessage ); virtual;
                  Function ModificationMessage: PBMessage; {const}
                  Procedure SetSnoozeAmount( Data: Int32 ); virtual;
                  Function SnoozeAmount: Int32; {const}
                  Procedure SetKeyIncrementValue( NewValue: Int32 ); virtual;
                  Function KeyIncrementValue: Int32; {const}
                  Procedure SetHashMarkCount( Count: Int32 ); virtual;
                  Function HashMarkCount: Int32; {const}
                  Procedure SetHashMarks( Where: Hash_Mark_Location ); virtual;
                  Function HasMarks: Hash_Mark_Location; {const}
                  Procedure SetStyle( S: Thumb_Style ); virtual;
                  Function Style: Thumb_Style; {const}
                  Procedure SetBarColor( Data: RGB_Color ); virtual;
                  Function BarColor: RGB_Color; {const}
                  Procedure UseFillColor( Data: Bool; Const C: {=null} RGB_Color ); virtual;
                  Function FillColor( Var Data: RGB_Color ): Bool; {const}
                  Function OffscreenView: PBView; {const}
                  Function GetOrientation: Orientation; {const}
                  Procedure SetOrientation( Data: Orientation ); virtual;
                  Function BarThickness: Float; {const}
                  Procedure SetBarThickness( Thickness: Float ); virtual;
                  Procedure SetFont( Const Font: BFont; Properties: {=B_Font_All} UInt32 ); virtual;
                 private
                  Procedure _DrawBlockThumb;
                  Procedure _DrawTriangleThumb;
                  Function _Location: BPoint; {const}
                  Procedure _SetLocation( P: BPoint );
                  Function _MinPosition: Float; {const}
                  Function _MaxPosition: Float; {const}
                 { Procedure _ReservedSlider1; virtual }
                 { Procedure _ReservedSlider2; virtual }
                 { Procedure _ReservedSlider3; virtual }
                  Procedure _ReservedSlider4; virtual;
                  Procedure _ReservedSlider5; virtual;
                  Procedure _ReservedSlider6; virtual;
                  Procedure _ReservedSlider7; virtual;
                  Procedure _ReservedSlider8; virtual;
                  Procedure _ReservedSlider9; virtual;
                  Procedure _ReservedSlider10; virtual;
                  Procedure _ReservedSlider11; virtual;
                  Procedure _ReservedSlider12; virtual;
                 { BSlider &operator=(const BSlider &) }
                  Procedure _InitObject;
                 private
                  fModificationMessage: PBMessage;
                  fSnoozeAmount: Int32;
                  fBarColor,
                  fFillColor: RGB_Color;
                  fUseFillColor: Bool;
                  fMinLimitStr,
                  fMaxLimitStr: PString;
                  fMinValue,
                  fMaxValue,
                  fKeyIncrementValue: Int32;
                  fHashMarkCount: Int32;
                  fHashMarks: Hash_Mark_Location;
                  fOffScreenBits: PBBitmap;
                  fOffScreenView: PBView;
                  fStyle: Thumb_Style;
                  fLocation,
                  fInitialLocation: BPoint;
                  fOrientation: Orientation;
                  fBarThickness: Float;
                  _Reserved_BSlider: packed array [ 1 .. 8 ] of UInt32;
                End;

{-------------------------------------------}
{ StatusBar.h - Copyright 1996-1998, Be Inc }
{-------------------------------------------}

    Type
      BStatusBar = Class( BView )
                    public
                     Constructor BStatusBar( _Frame: BRect; _Name, _Label, {=null} Trailing_Label: {=null} PString );
                     Constructor BStatusBar( Var Data: BMessage );
                     Destructor finishBStatusBar; virtual;
                     Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                     Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; Virtual; {const}
                     Procedure AttachedToWindow; virtual;
                     Procedure MessageReceived( Var Msg: BMessage ); virtual;
                     Procedure Draw( UpdateRect: BRect ); virtual;
                     Procedure SetBarColor( Color: RGB_Color ); virtual;
                     Procedure SetBarHeight( Height: Float ); virtual;
                     Procedure SetText( Str: PString ); virtual;
                     Procedure SetTrailingText( Str: PString ); virtual;
                     Procedure SetMaxValue( Max: Float ); virtual;
                     Procedure Update( Delta: Float; Main_Text, {=null} Trailing_Text: {=null} PString ); virtual;
                     Procedure Reset( NewLabel, {=null} Trailing_Label: {=null} PString ); virtual;
                     Function CurrentValue: Float; {const}
                     Function MaxValue: Float; {const}
                     Function BarColor: RGB_Color; {const}
                     Function BarHeight: Float; {const}
                     Function GetText: PString; {const}
                     Function TrailingText: PString; {const}
                     Function GetLabel: PString; {const}
                     Function TrailingLabel: PString; {const}
                     Procedure MouseDown( Pt: BPoint ); virtual;
                     Procedure MouseUp( Pt: BPoint ); virtual;
                     Procedure WindowActivated( State: Bool ); virtual;
                     Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                     Procedure DetachedFromWindow; virtual;
                     Procedure FrameMoved( New_Position: BPoint ); virtual;
                     Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                     Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                     Procedure ResizeToPreferred; virtual;
                     Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                     Procedure MakeFocus( State: {=true} Bool ); virtual;
                     Procedure AllAttached; virtual;
                     Procedure AllDatached; virtual;
                     Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                    {reserved}
                     Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                    private
                     Procedure _ReservedStatusBar1; virtual;
                     Procedure _ReservedStatusBar2; virtual;
                     Procedure _ReservedStatusBar3; virtual;
                     Procedure _ReservedStatusBar4; virtual;
                    { BStatusBar &operator=(const BStatusBar &) }
                     Procedure InitObject( L, Aux_L: PString );
                     Procedure SetTextData( Var PP: PString; Str: PString );
                     Procedure FillBar( R: BRect );
                     Procedure Resize;
                     Procedure _Draw( UpdateRect: BRect; Bar_Only: Bool );
                    private
                     fLabel,
                     fTrailingLabel,
                     fText,
                     fTrailingText: PString;
                     fMax,
                     fCurrent,
                     fBarHeight,
                     fTrailingWidth: Float;
                     fBarColor: RGB_Color;
                     fEraseText,
                     fEraseTrailingText: Float;
                     fCustomBarHeight,
                     _Pad1,
                     _Pad2,
                     _Pad3: Bool;
                     _Reserved_BStatusBar: packed array [ 1 .. 3 ] of UInt32;
                   End;

{--------------------------------------------}
{ StringView.h - Copyright 1992-1998, Be Inc }
{--------------------------------------------}

    Type
      BStringView = Class( BView )
                     public
                      Constructor BStringView( _Bounds: BRect; _Name, Text: PString; ResizeFlags, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw} UInt32 );
                      Constructor BStringView( Var Data: BMessage );
                      Destructor finishBStringView; virtual;
                      Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                      Function Archive( Var Data: BMEssage; Deep: {=true} Bool ): Status_T; virtual; {const}
                      Procedure SetText( Text: PString );
                      Function Text: PString; {const}
                      Procedure SetAlignment( Flag: Alignment );
                      Function GetAlignment: Alignment; {const}
                      Procedure AttachedToWindow; virtual;
                      Procedure Draw( _Bounds: BRect ); virtual;
                      Procedure MessageReceived( Var Msg: BMessage ); virtual;
                      Procedure MouseDown( Pt: BPoint ); virtual;
                      Procedure MouseUp( Pt: BPoint ); virtual;
                      Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                      Procedure DetachedFromWindow; virtual;
                      Procedure FrameMoved( New_Position: BPoint ); virtual;
                      Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                      Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                      Procedure ResizeToPreferred; virtual;
                      Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                      Procedure MakeFocus( State: {=true} Bool ); virtual;
                      Procedure AllAttached; virtual;
                      Procedure AllDetached; virtual;
                      Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                     {reserved}
                      Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                     private
                      Procedure _ReservedStringView1; virtual;
                      Procedure _ReservedStringView2; virtual;
                      Procedure _ReservedStringView3; virtual;
                     { BStringView &operator=(const BStringView &) }
                     private
                      fText: PString;
                      fAlign: Alignment;
                      _Reserved_BStringView: packed array [ 1 .. 3 ] of UInt32;
                    End;

{-----------------------------------------}
{ TabView.h - Copyright 1997-1998, Be Inc }
{-----------------------------------------}

    Const
     {enum tab_position}
      B_Tab_First = 999;
      B_Tab_Front = 1000;
      B_Tab_Any = 1001;

    Type
      Tab_Position = LongInt; {enum}
      BTab = Class( BArchivable )
              public
               Constructor BTab( Var Contents: {=null} BView );
               Destructor finishBTab; virtual;
               Constructor BTab( Var Data: BMessage );
               Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
               Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
               Function Perform( D: UInt32; Var Arg ): Status_T; virtual;
               Function GetLabel: PString; {const}
               Procedure SetLabel( NewLabel: PString ); virtual;
               Function IsSelected: Bool; {const}
               Procedure Select( Var Owner: BView ); virtual;
               Procedure Deselect; virtual;
               Procedure SetEnabled( _On: Bool ); virtual;
               Function IsEnabled: Bool; {const}
               Procedure MakeFocus( Infocus: {=true} Bool );
               Function IsFocus: Bool; {const}
              { sets/gets the view to be displayed for this tab }
               Procedure SetView( Var Contents: BView ); virtual;
               Function View: PBView; {const}
               Procedure DrawFocusMark( Var Owner: BView; TabFrame: BRect ); virtual;
               Procedure DrawLabel( Var Owner: BView; TabFrame: BRect ); virtual;
               Procedure DrawTab( Var Owner: BView; TabFrame: BRect; Data: Tab_Position; Full: {=true} Bool ); virtual;
              private
               Procedure _ReservedTab1; virtual;
               Procedure _ReservedTab2; virtual;
               Procedure _ReservedTab3; virtual;
               Procedure _ReservedTab4; virtual;
               Procedure _ReservedTab5; virtual;
               Procedure _ReservedTab6; virtual;
               Procedure _ReservedTab7; virtual;
               Procedure _ReservedTab8; virtual;
               Procedure _ReservedTab9; virtual;
               Procedure _ReservedTab10; virtual;
               Procedure _ReservedTab11; virtual;
               Procedure _ReservedTab12; virtual;
              { BTab &operator=(const BTab &) }
              private
               fEnabled,
               fSelected,
               fFocus: Bool;
               fView: PBView;
               _Reserved_BTab: packed array [ 1 .. 12 ] of UInt32;
             End;
      PBTab = ^BTab;
      BTabView = Class( BView )
                  public
                   Constructor BTabView( _Frame: BRect; _Name: PString; Width: {=B_Width_As_Usual} Button_Width; _ResizingMode, {=B_Follow_All}
                                         Flags_: {=B_Full_Update_On_Resize or B_Will_Draw or B_Navigable_Jump of B_Frame_Events of B_Navigable} UInt32 );
                   Destructor finishBTabView; virtual;
                   Constructor BTabView( Var Data: BMessage );
                   Function Instantiate( Var Data: BMessage ): PBArchivable; {static}
                   Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; virtual; {const}
                   Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                   Procedure WindowActivated( State: Bool ); virtual;
                   Procedure AttachedToWindow; virtual;
                   Procedure AllAttached; virtual;
                   Procedure AllDetached; virtual;
                   Procedure DetachedFromWindow; virtual;
                   Procedure MessageReceived( Var Msg: BMessage ); virtual;
                   Procedure FrameMoved( New_Position: BPoint ); virtual;
                   Procedure FrameResized( W, H: Float ); virtual;
                   Procedure KeyDown( Bytes: PString; NumBytes: Int32 ); virtual;
                   Procedure MouseDown( Pt: BPoint ); virtual;
                   Procedure MouseUp( Pt: BPoint ); virtual;
                   Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                   Procedure Pulse; virtual;
                   Procedure Select( TabIndex: Int32 ); virtual;
                   Function Selection: Int32; {const}
                   Procedure MakeFocus( FocusState: {=true} Bool ); virtual;
                   Procedure SetFocusTab( TabIndex: Int32; FocusState: Bool ); virtual;
                   Function FocusTab: Int32; {const}
                   Procedure Draw( Data: BRect ); virtual;
                   Function DrawTabs: BRect; virtual;
                   Procedure DrawBox( SelectedTabFrame: BRect ); virtual;
                   Function TabFrame( TabIndex: Int32 ): BRect; virtual; {const}
                   Procedure SetFlags( NewFlags: UInt32 ); virtual;
                   Procedure SetResizingMode( Mode: UInt32 ); virtual;
                   Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                   Procedure ResizeToPreferred; virtual;
                   Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                   Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                   Procedure AddTab( Var TabContents: BView; Var Tab: {=null} BTab ); virtual;
                  {$IfNDef _PR3_Compatible_}
                   Function RemoveTab( TabIndex: Int32 ): PBTab; virtual;
                  {$Else}
                   Function RemoveTab( TabIndex: Int32 ): PBTab; virtual; {const}
                  {$EndIf}
                   Function TabAt( TabIndex: Int32 ): PBTab; virtual; {const}
                   Procedure SetTabWidth( S: Button_Width ); virtual;
                   Function TabWidth: Button_Width; {const}
                   Procedure SetTabHeight( Height: Float ); virtual;
                   Function TabHeight: Float; {const}
                   Function ContainerView: PBView; {const}
                   Function CountTabs: Int32; {const}
                   Function ViewForTab( TabIndex: Int32 ): PBView; {const}
                  private
                   Procedure _InitObject;
                   Procedure _ReservedTabView1; virtual;
                   Procedure _ReservedTabView2; virtual;
                   Procedure _ReservedTabView3; virtual;
                   Procedure _ReservedTabView4; virtual;
                   Procedure _ReservedTabView5; virtual;
                   Procedure _ReservedTabView6; virtual;
                   Procedure _ReservedTabView7; virtual;
                   Procedure _ReservedTabView8; virtual;
                   Procedure _ReservedTabView9; virtual;
                   Procedure _ReservedTabView10; virtual;
                   Procedure _ReservedTabView11; virtual;
                   Procedure _ReservedTabView12; virtual;
                   Constructor BTabView( Const Data: BTabView );
                  { BTabView &operator=(const BTabView &) }
                  private
                   fTabList,
                   fContainerView: PBView;
                   fTabWidthSetting: Button_Width;
                   fTabWidth,
                   fTabHeight: Float;
                   fSelection,
                   fInitialSelection,
                   fFocus: Int32;
                   _Reserved_TabView: packed array [ 1 .. 12 ] of UInt32;
                 End;

{---------------------------------------------}
{ TextControl.h - Copyright 1996-1998, Be Inc }
{---------------------------------------------}

    Type
      P_BTextInput_ = ^_BTextInput_;
      BTextControl = Class( BControl )
                      public
                       Constructor BTextControl( _Frame: BRect; _Name, Label_, Initial_Text: PString; Var _Message: BMessage; RMask, {=B_Follow_Left or B_Follow_Top} _Flags: {=B_Will_Draw or B_Navigable} UInt32 );
                       Destructor finishBTextControl; virtual;
                       Constructor BTextControl( Var Data: BMessage );
                       Function Instantiate( Var Data: BMessage ): PBArchivable; {statis}
                       Function Archive( Var Data: BMessage; Deep: {=true} Bool ): Status_T; {const} virtual;
                       Procedure SetText( Text: PString ); virtual;
                       Function Text: PString; {const}
                       Procedure SetValue( NewValue: Int32 ); virtual;
                       Function Invoke( Var Msg: {=null} BMessage ): Status_T; virtual;
                       Function TextView: PBTextView; {const}
                       Procedure SetModificationMessage( Var _Message: BMessage ); virtual;
                       Function ModificationMessage: PBMessage; {const}
                       Procedure SetAlignment( Label_, _Text: Alignment ); virtual;
                       Procedure GetAlignment( Var Label_, _Text: Alignment ); {const}
                       Procedure SetDivider( Dividing_Line: Float ); virtual;
                       Function Divider: Float; {const}
                       Procedure Draw( UpdateRect: BRect ); virtual;
                       Procedure MouseDown( Where: BPoint ); virtual;
                       Procedure AttachedToWindow; virtual;
                       Procedure MakeFocus( FocusState: {=true} Bool ); virtual;
                       Procedure SetEnabled( State: Bool ); virtual;
                       Procedure FrameMoved( New_Postion: BPoint ); virtual;
                       Procedure FrameResized( New_Width, New_Height: Float ); virtual;
                       Procedure WindowActivated( Active: Bool ); virtual;
                       Procedure GetPreferredSize( Var Width, Height: Float ); virtual;
                       Procedure ResizeToPreferred; virtual;
                       Procedure MessageReceived( Var Msg: BMessage ); virtual;
                       Function ResolveSpecifier( Var Msg: BMessage; Index: Int32; Var Specifier: BMessage; Form: Int32; _Property: PString ): PBHandler; virtual;
                       Procedure MouseUp( Pt: BPoint ); virtual;
                       Procedure MouseMoved( Pt: BPoint; Code: UInt32; Const Msg: BMessage ); virtual;
                       Procedure DetachedFromWindow; virtual;
                       Procedure AllAttached; virtual;
                       Procedure AllDetached; virtual;
                       Function GetSupportedSuites( Var Data: BMessage ): Status_T; virtual;
                       Procedure SetFlags( NewFlags: UInt32 ); virtual;
                      {reserved}
                       Function Perform( D: Perform_Code; Var Arg ): Status_T; virtual;
                      private
                      { friend class _BTextInput_ }
                       Procedure _ReservedTextControl1; virtual;
                       Procedure _ReservedTextControl2; virtual;
                       Procedure _ReservedTextControl3; virtual;
                       Procedure _ReservedTextControl4; virtual;
                      { BTextControl &operator=(const BTextControl &) }
                       Procedure CommitValue;
                       Procedure InitData( Label_, Initial_Text: PString; Var Data: {=Nill} BMessage );
                      private
                       fText: P_BTextInput_;
                       fLabel2: PString;
                       fModificationMessage: PBMessage;
                       fLabelAlign: Alignment;
                       fDivider: Float;
                       fPrevWidth,
                       fPrevHeight: UInt16;
                       _Reserved_BTextControl: packed array [ 1 .. 3 ] of UInt32;
                      {$IfNDef _PR3_Compatible_}
                       _More_Reserved_BTextControl: packed array [ 1 .. 4 ] of UInt32;
                      {$EndIf}
                       fClean,
                       fSkipSetFlags,
                       fUnusedBool1,
                       fUnusedBool2: Bool;
                     End;

{------------------------------------------------}
{ UnicodeBlockObjects.h - Copyright 1998, Be Inc }
{------------------------------------------------}

   { Unicode block list with their unicode encoding range }
    Var
      B_Basic_Latin_Block,
      B_Latin1_Supplement_Block,
      B_Latin_Extended_A_Block,
      B_Latin_Extended_B_Block,
      B_IPA_Extensions_Block,
      B_Spacing_Modifier_Letters_Block,
      B_Combining_Diacritical_Marks_Block,
      B_Basic_Greek_Block,
      B_Greek_Symbols_And_Coptic_Block,
      B_Cyrillic_Block,
      B_Armenian_Block,
      B_Basic_Hebrew_Block,
      B_Hebrew_Extended_Block,
      B_Basic_Arabic_Block,
      B_Arabic_Extended_Block,
      B_Devanagari_Block,
      B_Bengali_Block,
      B_Gurmukhi_Block,
      B_Gujarati_Block,
      B_Oriya_Block,
      B_Tamil_Block,
      B_Telugu_Block,
      B_Kennada_Block,
      B_Malayalam_Block,
      B_Thai_Block,
      B_Lao_Block,
      B_Basic_Georgian_Block,
      B_Georgian_Extended_Block,
      B_Hangul_Jamo_Block,
      B_Latin_Extended_Additional_Block,
      B_Greek_Extended_Block,
      B_General_Punctuation_Block,
      B_Superscripts_And_Subscripts_Block,
      B_Currency_Symbols_Block,
      B_Combining_Marks_For_Symbols_Block,
      B_Letterlike_Symbols_Block,
      B_Number_Forms_Block,
      B_Arrows_Block,
      B_Mathematical_Operators_Block,
      B_Miscellaneous_Technical_Block,
      B_Control_Pictures_Block,
      B_Optical_Character_Recognition_Block,
      B_Enclosed_Alphanumerics_Block,
      B_Box_Drawing_Block,
      B_Block_Elements_Block,
      B_Geometric_Shapes_Block,
      B_Miscellaneous_Symbols_Block,
      B_Dingbats_Block,
      B_CJK_Symbols_And_Punctuation_Block,
      B_Hiragana_Block,
      B_Katakana_Block,
      B_Bopomofo_Block,
      B_Hangul_Compatibility_Jamo_Block,
      B_CJK_Miscellaneous_Block,
      B_Enclosed_CJK_Letters_And_Months_Block,
      B_CJK_Compatibility_Block,
      B_Hangul_Block,
      B_High_Surrogates_Block,
      B_Low_Surrogates_Block,
      B_CJK_Unified_Ideographs_Block,
      B_Private_Use_Area_Block,
      B_CJK_Compatibility_Ideographs_Block,
      B_Alphabetic_Presentation_Forms_Block,
      B_Arabic_Presentation_Forms_A_Block,
      B_Combining_Half_Marks_Block,
      B_CJK_Compatibility_Forms_Block,
      B_Small_Form_Variants_Block,
      B_Arabic_Presentation_Forms_B_Block,
      B_Halfwidth_And_Fullwidth_Forms_Block,
      B_Specials_Block,
      B_Tibetan_Block: Unicode_Block;

{-------------------------------------------}
{ Resources.h - Copyright 1992-1998, Be Inc }
{-------------------------------------------}

    Type
      BResources = Class
                    public
                     Constructor BResources;
                     { An empty BResources can be added to; then use WriteTo() to save.
                       You can load all resources from a file into memory without hanging
                       on to the file by doing new BResources(); MergeFrom(file); PreloadResourceType(0). }
                     Constructor BResources( Const _File: BFile; Truncate: {=false} Bool );
                     Destructor finishBResources; virtual;
                     Function SetTo( Const _File: BFile; Truncate: {=false} Bool ): Status_T;
                     Function GetFile: BFile; {const}
                     Function LoadResource( CType: Type_Code; Id: Int32; Var Out_Size: Size_T ): Pointer; {const}
                      { The resource file owns this pointer, it is valid until
                        this particular resource gets removed or changed.
                        AddResource(), RemoveResource(), WriteResource()
                        and MergeFrom() all could accomplish this. }
                     Function LoadResource( CType: Type_Code; Name: PString; Var Out_Size: Size_T ): Pointer; {const}
                     Function PreloadResourceType( CType: {=0} Type_Code ): Status_T;
                      { If you know you're going to use all your resources, you can preload them for faster access.
                        Pre-loads all resources into memory if 0. }
                     Function Sync: Status_T; { Writes back all data to file from whence it came. }
                     Function MergeFrom( Var From_File: BFile ): Status_T;
                      { Adds resources in from_file to this object. Makes copy of "from_file" for getting at the data when necessary.
                        Thus, don't overwrite that file while this object is still live. }
                     Function WriteTo( Var New_File: BFile ): Status_T;
                      { Like a "SetTo()" with truncate without flushing data followed by a "Sync()" }
                     Function AddResource( CType: Type_Code; Id: Int32; Const Data; Data_Size: Size_T; Name: {=null} PString ): Status_T;
                     Function HasResource( CType: Type_Code; Id: Int32 ): Bool;
                     Function HasResource( CType: Type_Code; Name: PString ): Bool;
                     Function GetResourceInfo( ResIndex: Int32; Var TypeFound: Type_Code; Var IdFound: Int32; Var NameFound: PString; Var Size: Size_T ): Bool;
                     Function GetResourceInfo( CType: Type_Code; ResIndex: Int32; Var IdFound: Int32; Var NameFound: PString; Var Size: Size_T ): Bool;
                     Function GetResourceInfo( CType: Type_Code; Id: Int32; Var NameFount: PString; Var Size: Size_T ): Bool;
                     Function GetResourceInfo( CType: Type_Code; Name: PString; Var IdFound: Int32; Var Size: Size_T ): Bool;
                     Function GetResourceInfo( Const Resource; Var Out_Type: Type_Code; Var Out_Id: Int32; Var Out_Size: Size_T; Var Out_Name: PString ): Bool;
                      { If you got a resource pointer from LoadResource(),
                        you can find your way back to it using this function! }
                     Function RemoveResource( Const Resource ): Status_T;
                      { Same thing here; you can use the actual pointer as an ID. }
                     Function RemoveResource( CType: Type_Code; Id: Int32 ): Integer;
                    { DEPRECATED API STARTS HERE }
                     Function WriteResource( CType: Type_Code; Id: Int32; Const Data; Offset: Off_T; Data_Size: Size_T ): Status_T; {Deprecated}
                     Function ReadResource( CType: Type_Code; Id: Int32; Var Data; Offset: Off_T; Data_Size: Size_T ): Status_T; {Deprecated}
                     Function FindResource( CType: Type_Code; Id: Int32; Var Data_Size: Size_T ): Pointer; {Deprecated}
                     Function FindResource( CType: Type_Code; Name: PString; Var Data_Size: Size_T ): Pointer; {Deprecated}
                    {$IfNDef _PR3_Compatible_}
                    private
                     Procedure _ReservedResources1; virtual;
                     Procedure _ReservedResources2; virtual;
                     Procedure _ReservedResources3; virtual;
                     Procedure _ReservedResources4; virtual;
                     Procedure _ReservedResources5; virtual;
                     Procedure _ReservedResources6; virtual;
                     Procedure _ReservedResources7; virtual;
                     Procedure _ReservedResources8; virtual;
                    {$EndIf}
                    private
                     fFile: BFile;
                     M_Map: Pointer; {^_Res_Map}
                     Unused1: Pointer;
                     fReadOnly,
                     fDirty,
                     M_Pad_0,
                     M_Pad_1: Bool;
                    {$IfNDef _PR3_Compatible_}
                     _Reserved_BResources: packed array [ 1 .. 3 ] of UInt32;
                    {$EndIf}
                   End;

{-------------------------------------}
{ NodeInfo.h - Copyright 1998, Be Inc }
{-------------------------------------}

    Type
      PBNode = ^BNode;
      BNodeInfo = Class
                   public
                    Constructor BNodeInfo;
                    Constructor BNodeInfo( Var Node: BNode );
                    Destructor finishBNodeInfo; virtual;
                    Function SetTo( Var Node: BNode ): Status_T;
                    Function InitCheck: Status_T; {const}
                    Function GetType( _Type: PString ): Status_T; virtual; {const}
                    Function SetType( _Type: PString ): Status_T; virtual;
                    Function GetIcon( Var Icon: BBitmap; K: {=B_Large_Icon} Icon_Size ): Status_T; virtual; {const}
                    Function SetIcon( Const Icon: BBitmap; K: {=B_Large_Icon} Icon_Size ): Status_T; virtual;
                    Function GetPreferredApp( Signature: PString; Verb: {=B_Open} App_Verb ): Status_T; {const}
                    Function SetPreferredApp( Signature: PString; Verb: {=B_Open} App_Verb ): Status_T;
                    Function GetAppHint( Var Ref: Entry_Ref ): Status_T; {const}
                    Function SetAppHint( Const Ref: Entry_Ref ): Status_T;
                    Function GetTrackerIcon( Var Icon: BBitmap; K: {=B_Large_Icon} Icon_Size ): Status_T; {const}
                    Function GetTrackerIcon( Const Ref: Entry_Ref; Var Icon: BBitmap; K: {=B_Large_Icon} Icon_Size ): Status_T; {static}
                   private
                   { friend class BAppFileInfo }
                    Procedure _ReservedNodeInfo1; virtual;
                    Procedure _ReservedNodeInfo2; virtual;
                    Procedure _ReservedNodeInfo3; virtual;
                   { BNodeInfo &operator=(const BNodeInfo &) }
                    Constructor BNodeInfo( Const Data: BNodeInfo );
                   private
                    fNode: PBNode;
                    _Reserved_BNodeInfo: packed array [ 1 .. 2 ] of UInt32;
                    fCStatus: Status_T;
                  End;

{----------------------------------------}
{ AppFileInfo.h - Copyright 1998, Be Inc }
{----------------------------------------}

    Const
     {enum info_location}
      B_Use_Attributes = $1;
      B_Use_Resources = $2;
      B_Use_Both_Locations = $3;
     {enum version_kind}
      B_App_Version_Kind = 0; {?unspecified} {temp}
      B_System_Version_Kind = Succ( B_App_Version_Kind );


    Type
      Version_Info = packed Record
                              Major,
                              Middle,
                              Minor,
                              Variety,
                              Internal: UInt32;
                              Short_Info: packed array [ 1 .. 64 ] of Char;
                              Long_Info: packed array [ 1 .. 256 ] of Char;
                            End;
      Info_Location = LongInt; {enum}
      Version_Kind = LongInt; {enum}
      BAppFileInfo = Class( BNodeInfo )
                      public
                       Constructor BAppFileInfo;
                       Constructor BAppFileInfo( Var _File: BFile );
                       Destructor finishBAppFileInfo; virtual;
                       Function SetTo( Var _File: BFile ): Status_T;
                       Function GetType( _Type: PString ): Status_T; virtual; {const}
                       Function GetSignature( Sig: PString ): Status_T; {const}
                       Function GetAppFlags( Var Flags: UInt32 ): Status_T; {const}
                       Function GetSupportedTypes( Var Types: BMessage ): Status_T; {const}
                       Function GetIcon( Var Icon: BBitmap; Which: Icon_Size ): Status_T; {const}
                       Function GetVersionInfo( Var VInfo: Version_Info; K: Version_Kind ): Status_T; {const}
                       Function GetIconForType( Type_: PString; Var Icon: BBitmap; Which: Icon_Size ): Status_T; {const}
                       Function IsSupportedType( Type_: PString ): Bool; {const}
                       Function SetType( Type_: PString ): Status_T; virtual;
                       Function SetSignature( Sig: PString ): Status_T;
                       Function SetAppFlags( Flags: UInt32 ): Status_T;
                       Function SetSupportedTypes( Const Types: BMessage; Sync_All: Bool ): Status_T;
                       Function SetSupportedTypes( Const Types: BMessage ): Status_T;
                       Function SetIcon( Const Icon: BBitmap; Which: Icon_Size ): Status_T;
                       Function SetVersionInfo( Const VInfo: Version_Info; K: Version_Kind ): Status_T;
                       Function SetIconForType( Type_: PString; Const Icon: BBitmap; Which: Icon_Size ): Status_T;
                       Procedure SetInfoLocation( Loc: Info_Location );
                       Function IsUsingAttributes: Bool; {const}
                       Function IsUsingResources: Bool; {const}
                       Function Supports( Var Mt: BMimeType ): Bool; {const}
                      private
                      { typedef BNodeInfo inherited }
                      { friend status_t _update_mime_info_(const char *, int32) }
                      { friend status_t _real_update_app_(BAppFileInfo *, const char *, bool) }
                      { friend status_t _query_for_app_(BMimeType *, const char *, entry_ref *, version_info *) }
                      { friend class BRoster }
                       Procedure _ReservedAppFileInfo1; virtual;
                       Procedure _ReservedAppFileInfo2; virtual;
                       Procedure _ReservedAppFileInfo3; virtual;
                       Function SetSupTypesForAll( Var Data: BMimeType; Const Data2: BMessage ): Status_T; {static}
                      { BAppFileInfo &operator=(const BAppFileInfo &) }
                       Constructor BAppFileInfo( Const Data: BAppFileInfo );
                       Function _SetSupportedType( Const Types: BMessage ): Status_T;
                       Function UpdateFromRsrc: Status_T;
                       Function RealUpdateRsrcToAttr: Status_T;
                       Function UpdateMetaMime( Path: PString; Force: Bool; Var Changes_Mask: UInt32 ): Status_T; {const}
                       Function IsApp: Bool;
                       Function GetMetaMime( Var Meta: BMimeType ): Status_T; {const}
                      private
                       fResources: PBResources;
                       fWhere: Info_Location;
                       _Reserved_BAppFileInfo: packed array [ 1 .. 2 ] of UInt32;
                     End;

{-----------------------------------------}
{ SymLink.h - Copyright 1992-1998, Be Inc }
{-----------------------------------------}

    Type
      BSymLink = Class( BNode )
                  public
                   Constructor BSymLink;
                   Constructor BSymLink( Const Ref: Entry_Ref );
                   Constructor BSymLink( Const Entry: BEntry );
                   Constructor BSymLink( Path: PString );
                   Constructor BSymLink( Const Dir: BDirectory; Path: PString );
                   Constructor BSymLink( Const Link: BSymLink );
                   Destructor finishBSymLink; virtual;
                  { The ReadLink() functions return the contents of THIS symlink --
                    they don't traverse to the end of the "link chain".  Because
                    the linked-to path might be relative, we can't return a BPath here. }
                   Function ReadLink( Path: PString; Length: Size_T ): sSize_T;
                  { MakeLinkedPath reads the link, appends it to the first arg and returns
                    the whole thing in path.  It's up to the caller to pass the
                    correct dir--the function does not check to see if the returned
                    path is "correct" (indeed, it CAN'T check since the BSymLink object
                    doesn't know its own location).
                    If the linked-to path is absolute, then the dir is ignored. }
                   Function MakeLinkedPath( Dir: PString; Var Path: BPath ): sSize_T;
                   Function MakeLinkedPath( Const Dir: BDirectory; Var Path: BPath ): sSize_T;
                   Function IsAbsolute: Bool;
                  private
                   Procedure _MissingSymLink1; virtual;
                   Procedure _MissingSymLink2; virtual;
                   Procedure _MissingSymLink3; virtual;
                   Procedure _MissingSymLink4; virtual;
                   Procedure _MissingSymLink5; virtual;
                   Procedure _MissingSymLink6; virtual;
                  private
                   _MiddingData: packed array [ 1 .. 4 ] of UInt32;
                 End;

{----------------------------------------}
{ *.h - Copyright 1992-1999, Be Inc }
{----------------------------------------}
{----------------------------------------}
{ *.h - Copyright 1992-1999, Be Inc }
{----------------------------------------}

{temp}

    Type
      BMenuWindow = Class
                    End;
      BPrivateScreen = Class
                       End;
      _BInlineInput_ = Class
                       End;
      _BLineBuffer_ = Class
                      End;
      _BSession_ = Class
                   End;
      _BStyleBuffer_ = Class
                       End;
      _BTextChangeResult_ = Class
                            End;
      _BTextGapBuffer_ = Class
                         End;
      _BTextInput_ = Class
                     End;
      _BTextTrackState_ = Class
                          End;
      _BUndoBuffer_ = Class
                      End;
      _BWidthBuffer_ = Class
                       End;
      _ObserverList = Class
                      End;
      _ExtraMenuData_ = Class
                        End;
      _TContainerViewFilter_ = Class
                               End;
      _Server_Heap_ = Class
                      End;
      _Drag_Data_ = Class
                    End;
      _OProperty_Info_ = Class
                         End;
      _BPictureExtent_ = Class
                         End;
      Track_Data = Class
                   End;

{-----------------------------------------------------------------------------}

  Implementation

{-----------------------------------------------------------------------------}

   { inline BWindow,h }

    Procedure BWindow.Close;
      Begin
        Self.Quit;
      End;

{-----------------------------------------------------------------------------}

   { inline ByteOrder.h}

   {$IfDef Little_Endian }

    Function B_Host_To_LEndian_Double( Arg: Double ): Double;
      Begin
        B_Host_To_LEndian_Double := Arg;
      End;

    Function B_Host_To_LEndian_Float( Arg: Float ): Float;
      Begin
        B_Host_To_LEndian_Float := Arg;
      End;

    Function B_Host_To_LEndian_Int64( Arg: Int64 ): Int64;
      Begin
        B_Host_To_LEndian_Int64 := Arg;
      End;

    Function B_Host_To_LEndian_Int32( Arg: Int32 ): UInt32;
      Begin
        B_Host_To_LEndian_Int32 := Arg;
      End;

    Function B_Host_To_LEndian_Int16( Arg: Int16 ): UInt16;
      Begin
        B_Host_To_LEndian_Int16 := Arg;
      End;

    Function B_LEndian_To_Host_Double( Arg: Double ): Double;
      Begin
        B_LEndian_To_Host_Double := Arg;
      End;

    Function B_LEndian_To_Host_Float( Arg: Float ): Float;
      Begin
        B_LEndian_To_Host_Float := Arg;
      End;

    Function B_LEndian_To_Host_Int64( Arg: Int64 ): Int64;
      Begin
        B_LEndian_To_Host_Int64 := Arg;
      End;

    Function B_LEndian_To_Host_Int32( Arg: Int32 ): Int32;
      Begin
        B_LEndian_To_Host_Int32 := Arg;
      End;

    Function B_LEndian_To_Host_Int16( Arg: Int16 ): Int16;
      Begin
        B_LEndian_To_Host_Int16 := Arg;
      End;

   {$Else}

    Function B_Host_To_BEndian_Double( Arg: Double ): Double;
      Begin
        B_Host_To_BEndian_Double := Arg;
      End;

    Function B_Host_To_BEndian_Float( Arg: Float ): Float;
      Begin
        B_Host_To_BEndian_Float := Arg;
      End;

    Function B_Host_To_BEndian_Int64( Arg: Int64 ): Int64;
      Begin
        B_Host_To_BEndian_Int64 := Arg;
      End;

    Function B_Host_To_BEndian_Int32( Arg: Int32 ): Int32;
      Begin
        B_Host_To_BEndian_Int32 := Arg;
      End;

    Function B_Host_To_BEndian_Int16( Arg: Int16 ): Int16;
      Begin
        B_Host_To_BEndian_Int16 := Arg;
      End;

    Function B_BEndian_To_Host_Double( Arg: Double ): Double;
      Begin
        B_BEndian_To_Host_Double := Arg;
      End;

    Function B_BEndian_To_Host_Float( Arg: Float ): Float;
      Begin
        B_BEndian_To_Host_Float := Arg;
      End;

    Function B_BEndian_To_Host_Int64( Arg: Int64 ): Int64;
      Begin
        B_BEndian_To_Host_Int64 := Arg;
      End;

    Function B_BEndian_To_Host_Int32( Arg: Int32 ): Int32;
      Begin
        B_BEndian_To_Host_Int32 := Arg;
      End;

    Function B_BEndian_To_Host_Int16( Arg: Int16 ): Int16;
      Begin
        B_BEndian_To_Host_Int16 := Arg;
      End;

   {$EndIf}

{-----------------------------------------------------------------------------}

   { inline font.h }

    Constructor Unicode_Block.Unicode_Block;
      Begin
        fData[ 1 ] := 0;
        fData[ 2 ] := 0;
      End;

    Constructor Unicode_Block.Unicode_Block( Block2, Block1: Int64 );
      Begin
        fData[ 1 ] := Block1;
        fData[ 2 ] := Block2;
      End;

    Function Unicode_Block.Includes( Const Block: Unicode_Block ): Bool; {const}
      Begin
        Includes := ( ( fData[ 1 ] and Block.fData[ 1 ] ) = Block.fData[ 1 ] ) and ( ( fData[ 2 ] and Block.fData[ 2 ] ) = Block.fData[ 2 ] );
      End;

    Function Unicode_Block._And( Const Block: Unicode_Block ): Unicode_Block; {const}
      Var
        My_Result: Unicode_Block;
      Begin;
        My_Result.Unicode_Block;
        My_Result.fData[ 1 ] := fData[ 1 ] and Block.fData[ 1 ];
        My_Result.fData[ 2 ] := fData[ 2 ] and Block.fData[ 2 ];
        _And := My_Result;
      End;

    Function Unicode_Block._Or( Const Block: Unicode_Block ): Unicode_Block; {const}
      Var
        Res: Unicode_Block;
      Begin
        Res.Unicode_Block;
        Res.fData[ 1 ] := fData[ 1 ] or Block.fData[ 1 ];
        Res.fData[ 2 ] := fData[ 2 ] or Block.fData[ 2 ];
        _Or := Res;
      End;

    Function Unicode_Block.Assign( Const Block: Unicode_Block ): Unicode_Block;
      Begin
        fData[ 1 ] := Block.fData[ 1 ];
        fData[ 2 ] := Block.fData[ 2 ];
        Assign := Self;
      End;

    Function Unicode_Block.Equal( Const Block: Unicode_Block ): Bool; {const}
      Begin
        Equal := ( fData[ 1 ] = Block.fData[ 1 ] ) and ( fData[ 2 ] = Block.fData[ 2 ] );
      End;

    Function Unicode_Block.NotEqual( Const Block: Unicode_Block ): Bool; {const}
      Begin
        NotEqual := ( fData[ 1 ] <> Block.fData[ 1 ] ) or ( fData[ 2 ] <> Block.fData[ 2 ] );
      End;

{-----------------------------------------------------------------------------}

   { inline View.h }

    Function _Rule_( R1, R2, R3, R4: UInt32 ): UInt32; {inline}
      Begin
        { return ((r1 << 12) | (r2 << 8) | (r3 << 4) | r4) }
        _Rule_ := ( ( R1 shl 12 ) or ( R2 shl 8 ) or ( R3 shl 4 ) or R4 );
      End;

    Procedure BView.ScrollTo( X, Y: Float );
      Var
        MyPoint: BPoint;
      Begin
       { ScrollTo(BPoint(x, y)) }
        MyPoint.BPoint( X, Y );
        ScrollTo( MyPoint );
      End;

    Procedure BView.SetViewColor( Red, Green, Blue, Alpha: UChar ); {inline}
      Var
        A_Color: RGB_Color;
      Begin
        A_Color.Red := Red;
        A_Color.Blue := Blue;
        A_Color.Green := Green;
        A_Color.Alpha := Alpha;
        SetViewColor( A_Color );
      End;

    Procedure BView.SetHighColor( Red, Green, Blue, Alpha: UChar ); {inline}
      Var
        A_Color: RGB_Color;
      Begin
        A_Color.Red := Red;
        A_Color.Blue := Blue;
        A_Color.Green := Green;
        A_Color.Alpha := Alpha;
        SetHighColor( A_Color );
      End;

    Procedure BView.SetLowColor( Red, Green, Blue, Alpha: {=255} UChar ); {inline}
      Var
        A_Color: RGB_Color;
      Begin
        A_Color.Red := Red;
        A_Color.Blue := Blue;
        A_Color.Green := Green;
        A_Color.Alpha := Alpha;
        SetLowColor( A_Color );
      End;

{-----------------------------------------------------------------------------}

   { Inline String.h }

    Function BString.Length: Int32;
      Begin
       { return _privateData ? (*((int32 *)_privateData - 1) & $7fffffff) : 0; }
       { the most significant bit is reserved; accessing it in any way will case the computer to explode }
        If _PrivateData <> Nil
          then
            Length := LongInt( _PrivateData ) and $7FFFFFFF
          else
            Length := 0;
      End;

    Function BString._String: PString;
      Begin
        If _PrivateData = nil
          then
            _String := ''
          else
            _String := _PrivateData;
      End;

(*
      Function SetTo( Data: PString ): PBString;
      Function SetTo( Data: PString; _Length: Int32 ): PBString;
      Function SetTo( Const From: BString ): PBString; { BString &SetTo(const BString &from) }
      Function Adopt( From: BString ): PBString; {leaves <from> empty, avoiding a copy}
      Function SetTo( Const From: BString; _Length: Int32 ): PBString;
      Function Adopt( From: BString; _Length: Int32 ): PBString; {leaves <from> empty, avoiding a copy}
      Function SetTo( Data: Char; Count: Int32 ): PBString;
*)
    Function BString.SetTo( Data: PString ): PBString;
      Begin
       { return operator=(str) }
        _PRivateData := Data;
        SetTo := @Self;
      End;

   { inline char BString::operator[](int32 index) const }
     { return _privateData[index] }

    Function BString.ByteAt( Index: Int32 ): Char;
      Begin
        If ( _PrivateData = Nil ) or ( Index < 0 ) or ( Index > Length )
          then
            ByteAt := #0
          else
            ByteAt := _PrivateData[ Index ];
      End;

   { inline BString &BString::operator+=(const BString &string) }
     { _DoAppend(string.String(), string.Length()); return *this; }

    Function BString.Append( Data: BString ): PBString;
      Begin
        _DoAppend( Data._String, Data.Length );
        Append := @Self;
      End;

    Function BString.Append( Data: PString ): PBString;
      Begin
       { return operator+=(str) }
        Append := @Self;
      End;

   { inline bool BString::operator==(const BString &string) const }
     { return strcmp(String(), string.String()) == 0; }

   { inline bool BString::operator<(const BString &string) const }
     { return strcmp(String(), string.String()) < 0; }

   { inline bool BString::operator<=(const BString &string) const }
     { return strcmp(String(), string.String()) <= 0; }

   { inline bool BString::operator>=(const BString &string) const }
     { return strcmp(String(), string.String()) >= 0; }

   { inline bool BString::operator>(const BString &string) const }
     { return strcmp(String(), string.String()) > 0; }

   { inline bool BString::operator!=(const BString &string) const }
     { return strcmp(String(), string.String()) != 0; }

   { inline bool BString::operator!=(const char *str) const }
     { return !operator==(str); }

    Function OperatorLessThan( Data1: PString; Data2: BString ): Bool;
      Begin
       { return Data2 > Data1 }
        OperatorLessThan := StrCmp( Data1, Data2._String ) > 0;
      End;

    Function OperatorLessOrEqual( Data1: PString; Data2: BString ): Bool;
      Begin
       { return Data2 >= Data1 }
        OperatorLessOrEqual := StrCmp( Data1, Data2._String ) >= 0;
      End;

    Function OperatorEqual( Data1: PString; Data2: BString ): Bool;
      Begin
       { return Data2 == Data1 }
        OperatorEqual := StrCmp( Data1, Data2._String ) = 0;
      End;

    Function OperatorGreaterThan( Data1: PString; Data2: BString ): Bool;
      Begin
       { return Data2 < Data1 }
        OperatorGreaterThan := StrCmp( Data1, Data2._String ) < 0
      End;

    Function OperatorGreaterOrEqual( Data1: PString; Data2: BString ): Bool;
      Begin
       { return Data2 <= Data1 }
        OperatorGreaterOrEqual := StrCmp( Data1, Data2._String ) <= 0;
      End;

    Function OperatorNotEqual( Data1: PString; Data2: BString ): Bool;
      Begin
       { return Data2 != Data1 }
        OperatorNotEqual := StrCmp( Data1, Data2._String ) <> 0;
      End;

{-----------------------------------------------------------------------------}

   {Inline ChannelControl.h}

    Function BChannelControl.MinLimitList: PInt32;
      Begin
        MinLimitList := _M_Channel_Min;
      End;

    Function BChannelControl.MaxLimitList: PInt32;
      Begin
        MaxLimitList := _M_Channel_Max;
      End;

    Function BChannelControl.ValueList: PInt32;
      Begin
        ValueList := _M_Channel_Val;
      End;

{-----------------------------------------------------------------------------}

   { Inline ColorControl.h}

    Procedure BColorControl.SetValue( Color: RGB_Color );
      Var
        NewColor: Int32;
      Begin
        NewColor := ( Color.Red Shl 24 ) + ( Color.Green shl 16 ) + ( Color.Blue shl 8 );
        SetValue( NewColor );
      End;

{-----------------------------------------------------------------------------}

   {inline ListView.h}

    Procedure BListView.ScrollTo( X, Y: Float );
      Var
        Data: BPoint;
      Begin
        Data.BPoint( X, Y );
        ScrollTo( Data );
      End;

{-----------------------------------------------------------------------------}

   {inline MultiChannelControl.h}

    Function BMultiChannelControl.MinLimitList: PInt32; {const}
      Begin
        MinLimitList := _M_Channel_Min;
      End;

    Function BMultiChannelControl.MaxLimitList: PInt32; {const}
      Begin
        MaxLimitList := _M_Channel_Max;
      End;

    Function BMultiChannelControl.ValueList: PInt32; {const}
      Begin
        ValueList := _M_Channel_Val;
      End;

{-----------------------------------------------------------------------------}

   {inline Screen.h}

    Function BScreen.IndexForColor( RGB: RGB_Color ): UInt8;
      Begin
        IndexForColor := IndexForColor( RGB.Red, RGB.Green, RGB.Blue, RGB.Alpha );
      End;

{-----------------------------------------------------------------------------}

   { inline BMessage }

    Function BMessage.Da_Chunk_Hdr_Size: Int32;
      Begin
        Da_Chunk_Hdr_Size := SizeOf( Int32 );
      End;

    Function BMessage.Da_Chunk_Size( Var V: Var_Chunk ): Int32;
      Begin
       { return (v->fDataSize + da_chunk_hdr_size() + 7) & ~7 }
        Da_Chunk_Size := ( V.fDataSize + Da_Chunk_Hdr_Size + 7 ) and ( not 7 );
      End;

    Function BMessage.Da_First_Chunk( Var Da: Dyn_Array ): PVar_Chunk;
      Begin
       { return (var_chunk *) da_start_of_data(da) }
        Da_First_Chunk := PVar_Chunk( Da_Start_Of_Data( DA ) );
      End;

    Function BMessage.Da_Next_Chunk( Var V: Var_Chunk ): PVar_Chunk;
      Begin
       { return (var_chunk *) (((char*) v) + da_chunk_size(v)) }
        Da_Next_Chunk := PVar_Chunk( @V + Da_Chunk_Size( V ) );
      End;

    Function BMessage.Da_Chunk_Ptr( Var Data ): PVar_Chunk;
      Begin
       { return (var_chunk*) (((char *) data) - da_chunk_hdr_size()) }
        Da_Chunk_Ptr := PVar_Chunk( PChar( Data ) - Da_Chunk_Hdr_Size );
      End;

    Function BMessage.Da_Pad_8( Val: Int32 ): Int32;
      Begin
       { return (val + 7) & ~7 }
        Da_Pad_8 := ( Val + 7 ) and ( not 7 );
      End;

    Function BMessage.Da_Total_Size( Var Da: Dyn_Array ): Int32;
      Begin
       { return (int32)sizeof(dyn_array) + da->fEntryHdrSize + da->fPhysicalBytes; }
{        Da_Total_Size := SizeOf( Dyn_Array ) + Da^.fEntryHdrSize + Da^.fPhysicalBytes; }
Da_Total_Size := 0;
      End;

    Function BMessage.Da_Start_Of_Data( Var Da: Dyn_Array ): PChar;
      Begin
       { return ((char *) da) + (sizeof(dyn_array) + da->fEntryHdrSize); }
{        Da_Start_Of_Data := Addr( Da ) + Da.fEntryHdrSize + SizeOf( Dyn_Array ); }
Da_Start_Of_Data := Nil;
      End;

    Function BMessage.Da_Is_Mini_Data( Var DA: Dyn_Array ): Bool;
      Begin
       { return ((da->fLogicalBytes <= (int32) UCHAR_MAX) && (da->fCount <= (int32) UCHAR_MAX));}
{        Da_Is_Mini_Data = ( Da.fLogicalBytes <= UChar_Max ) and ( Da.fCount <= UChar_Max ); }
Da_Is_Mini_Data := False;
      End;

{-----------------------------------------------------------------------------}

    Constructor BAppFileInfo.BAppFileInfo;
      external LinkLib name 'bappfileinfo$$bappfileinfo';

    Constructor BAppFileInfo.BAppFileInfo( Var _File: BFile );
      external LinkLib name 'bappfileinfo$$bappfileinfo';

    Destructor BAppFileInfo.finishBAppFileInfo;
      external LinkLib name 'bappfileinfo$$finishBAppFileInfo';

    Constructor BAppFileInfo.BAppFileInfo( Const Data: BAppFileInfo );
      external LinkLib name 'bappfileinfo$$bappfileinfo';

(*
                       Function SetTo( Var _File: BFile ): Status_T;
                       Function GetType( _Type: PString ): Status_T; virtual; {const}
                       Function GetSignature( Sig: PString ): Status_T; {const}
                       Function GetAppFlags( Var Flags: UInt32 ): Status_T; {const}
                       Function GetSupportedTypes( Var Types: BMessage ): Status_T; {const}
                       Function GetIcon( Var Icon: BBitmap; Which: Icon_Size ): Status_T; {const}
                       Function GetVersionInfo( Var VInfo: Version_Info; K: Version_Kind ): Status_T; {const}
                       Function GetIconForType( Type_: PString; Var Icon: BBitmap; Which: Icon_Size ): Status_T; {const}
                       Function IsSupportedType( Type_: PString ): Bool; {const}
                       Function SetType( Type_: PString ): Status_T; virtual;
                       Function SetSignature( Sig: PString ): Status_T;
                       Function SetAppFlags( Flags: UInt32 ): Status_T;
                       Function SetSupportedTypes( Const Types: BMessage; Sync_All: Bool ): Status_T;
                       Function SetSupportedTypes( Const Types: BMessage ): Status_T;
                       Function SetIcon( Const Icon: BBitmap; Which: Icon_Size ): Status_T;
                       Function SetVersionInfo( Const VInfo: Version_Info; K: Version_Kind ): Status_T;
                       Function SetIconForType( Type_: PString; Const Icon: BBitmap; Which: Icon_Size ): Status_T;
                       Procedure SetInfoLocation( Loc: Info_Location );
                       Function IsUsingAttributes: Bool; {const}
                       Function IsUsingResources: Bool; {const}
                       Function Supports( Var Mt: BMimeType ): Bool; {const}
                      private
                      { typedef BNodeInfo inherited }
                      { friend status_t _update_mime_info_(const char *, int32) }
                      { friend status_t _real_update_app_(BAppFileInfo *, const char *, bool) }
                      { friend status_t _query_for_app_(BMimeType *, const char *, entry_ref *, version_info * ) }
                      { friend class BRoster }
                       Procedure _ReservedAppFileInfo1; virtual;
                       Procedure _ReservedAppFileInfo2; virtual;
                       Procedure _ReservedAppFileInfo3; virtual;
                       Function SetSupTypesForAll( Var Data: BMimeType; Const Data2: BMessage ): Status_T; {static}
                      { BAppFileInfo &operator=(const BAppFileInfo &) }
                       Constructor BAppFileInfo( Const Data: BAppFileInfo );
                       Function _SetSupportedType( Const Types: BMessage ): Status_T;
                       Function UpdateFromRsrc: Status_T;
                       Function RealUpdateRsrcToAttr: Status_T;
                       Function UpdateMetaMime( Path: PString; Force: Bool; Var Changes_Mask: UInt32 ): Status_T; {const}
                       Function IsApp: Bool;
                       Function GetMetaMime( Var Meta: BMimeType ): Status_T; {const}
                      private
                       fResources: PBResources;
                       fWhere: Info_Location;
                       _Reserved_BAppFileInfo: packed array [ 1 .. 2 ] of UInt32;
                     End;
*)

{-----------------------------------------------------------------------------}
{-----------------------------------------------------------------------------}
{-----------------------------------------------------------------------------}

  Begin
   { from View.h }
    _Resize_Mask_ := not ( B_Full_Update_On_Resize or _B_Reserved1_ or B_Will_Draw or B_Pulse_Needed or
                           B_Navigable_Jump or B_Frame_Events or B_Navigable or B_SubPixel_Precise or
                           B_Draw_On_Children or B_Input_Method_Aware or _B_Reserved7_ );
    B_Follow_All_Sides := _Rule_( _View_Top_, _View_Left_, _View_Bottom_, _View_Right_ );
    B_Follow_All := B_Follow_All_Sides;
    B_Follow_Left := _Rule_( 0, _View_Left_, 0, _View_Left_ );
    B_Follow_Right := _Rule_( 0, _View_Right_, 0, _View_Right_ );
    B_Follow_Left_Right := _Rule_( 0, _View_Left_, 0, _View_Right_ );
    B_Follow_H_Center := _Rule_( 0, _View_Center_, 0, _View_Center_ );
    B_Follow_Top := _Rule_( _View_Top_, 0, _View_Top_, 0 );
    B_Follow_Bottom := _Rule_( _View_Bottom_, 0, _View_Bottom_, 0 );
    B_Follow_Top_Bottom := _Rule_( _View_Top_, 0, _View_Bottom_, 0 );
    B_Follow_V_Center := _Rule_( _View_Center_, 0, _View_Center_, 0 );
   { from UnicodeBlockObjects.h }
    B_Basic_Latin_Block.Unicode_Block( { 0000 - 007F } $0, $1 );
    B_Latin1_Supplement_Block.Unicode_Block( { 0080 - 00FF } $0, $2 );
    B_Latin_Extended_A_Block.Unicode_Block( { 0100 - 017F } $0, $4 );
    B_Latin_Extended_B_Block.Unicode_Block( { 0180 - 024F } $0, $8 );
    B_IPA_Extensions_Block.Unicode_Block( { 0250 - 02AF } $0, $10 );
    B_Spacing_Modifier_Letters_Block.Unicode_Block( { 02B0 - 02FF } $0, $20 );
    B_Combining_Diacritical_Marks_Block.Unicode_Block( { 0300 - 036F } $0, $40 );
    B_Basic_Greek_Block.Unicode_Block( { 0370 - 03CF } $0, $80 );
    B_Greek_Symbols_And_Coptic_Block.Unicode_Block( { 03D0 - 03FF } $0, $100 );
    B_Cyrillic_Block.Unicode_Block( { 0400 - 04FF } $0, $200 );
    B_Armenian_Block.Unicode_Block( { 0530 - 058F } $0, $400 );
    B_Basic_Hebrew_Block.Unicode_Block( { 0590 - 05CF } $0, $800 );
    B_Hebrew_Extended_Block.Unicode_Block( { 05D0 - 05FF } $0, $1000 );
    B_Basic_Arabic_Block.Unicode_Block( { 0600 - 0670 } $0, $2000 );
    B_Arabic_Extended_Block.Unicode_Block( { 0671 - 06FF } $0, $4000 );
    B_Devanagari_Block.Unicode_Block( { 0900 - 097F } $0, $8000 );
    B_Bengali_Block.Unicode_Block( { 0980 - 09FF } $0, $10000 );
    B_Gurmukhi_Block.Unicode_Block( { 0A00 - 0A7F } $0, $20000 );
    B_Gujarati_Block.Unicode_Block( { 0A80 - 0AFF } $0, $40000 );
    B_Oriya_Block.Unicode_Block( { 0B00 - 0B7F } $0, $80000 );
    B_Tamil_Block.Unicode_Block( { 0B80 - 0BFF } $0, $100000 );
    B_Telugu_Block.Unicode_Block( { 0C00 - 0C7F } $0, $200000 );
    B_Kennada_Block.Unicode_Block( { 0C80 - 0CFF } $0, $400000 );
    B_Malayalam_Block.Unicode_Block( { 0D00 - 0D7F } $0, $800000 );
    B_Thai_Block.Unicode_Block( { 0E00 - 0E7F } $0, $1000000 );
    B_Lao_Block.Unicode_Block( { 0E80 - 0EFF } $0, $2000000 );
    B_Basic_Georgian_Block.Unicode_Block( { 10A0 - 10CF } $0, $4000000 );
    B_Georgian_Extended_Block.Unicode_Block( { 10D0 - 10FF } $0, $8000000 );
    B_Hangul_Jamo_Block.Unicode_Block( { 1100 - 11FF } $0, $10000000 );
    B_Latin_Extended_Additional_Block.Unicode_Block( { 1E00 - 1EFF } $0, $20000000 );
    B_Greek_Extended_Block.Unicode_Block( { 1F00 - 1FFF } $0, $40000000 );
    B_General_Punctuation_Block.Unicode_Block( { 2000 - 206F } $0, $80000000 );
    B_Superscripts_And_Subscripts_Block.Unicode_Block( { 2070 - 209F } $0, $100000000 );
    B_Currency_Symbols_Block.Unicode_Block( { 20A0 - 20CF } $0, $200000000 );
    B_Combining_Marks_For_Symbols_Block.Unicode_Block( { 20D0 - 20FF } $0, $400000000 );
    B_Letterlike_Symbols_Block.Unicode_Block( { 2100 - 214F } $0, $800000000 );
    B_Number_Forms_Block.Unicode_Block( { 2150 - 218F } $0, $1000000000 );
    B_Arrows_Block.Unicode_Block( { 2190 - 21FF } $0, $2000000000 );
    B_Mathematical_Operators_Block.Unicode_Block( { 2200 - 22FF } $0, $4000000000 );
    B_Miscellaneous_Technical_Block.Unicode_Block( { 2300 - 23FF } $0, $8000000000 );
    B_Control_Pictures_Block.Unicode_Block( { 2400 - 243F } $0, $10000000000 );
    B_Optical_Character_Recognition_Block.Unicode_Block( { 2440 - 245F } $0, $20000000000 );
    B_Enclosed_Alphanumerics_Block.Unicode_Block( { 2460 - 24FF } $0, $40000000000 );
    B_Box_Drawing_Block.Unicode_Block( { 2500 - 257F } $0, $80000000000 );
    B_Block_Elements_Block.Unicode_Block( { 2580 - 259F } $0, $100000000000 );
    B_Geometric_Shapes_Block.Unicode_Block( { 25A0 - 25FF } $0, $200000000000 );
    B_Miscellaneous_Symbols_Block.Unicode_Block( { 2600 - 26FF } $0, $400000000000 );
    B_Dingbats_Block.Unicode_Block( { 2700 - 27BF } $0, $800000000000 );
    B_CJK_Symbols_And_Punctuation_Block.Unicode_Block( { 3000 - 303F } $0, $1000000000000 );
    B_Hiragana_Block.Unicode_Block( { 3040 - 309F } $0, $2000000000000 );
    B_Katakana_Block.Unicode_Block( { 30A0 - 30FF } $0, $4000000000000 );
    B_Bopomofo_Block.Unicode_Block( { 3100 - 312F } $0, $8000000000000 );
    B_Hangul_Compatibility_Jamo_Block.Unicode_Block( { 3130 - 318F } $0, $10000000000000 );
    B_CJK_Miscellaneous_Block.Unicode_Block( { 3190 - 319F } $0, $20000000000000 );
    B_Enclosed_CJK_Letters_And_Months_Block.Unicode_Block( { 3200 - 32FF } $0, $40000000000000 );
    B_CJK_Compatibility_Block.Unicode_Block( { 3300 - 33FF } $0, $80000000000000 );
    B_Hangul_Block.Unicode_Block( { AC00 - D7AF } $0, $100000000000000 );
    B_High_Surrogates_Block.Unicode_Block( { D800 - DBFF } $0, $200000000000000 );
    B_Low_Surrogates_Block.Unicode_Block( { DC00 - DFFF } $0, $400000000000000 );
    B_CJK_Unified_Ideographs_Block.Unicode_Block( { 4E00 - 9FFF } $0, $800000000000000 );
    B_Private_Use_Area_Block.Unicode_Block( { E000 - F8FF } $0, $1000000000000000 );
    B_CJK_Compatibility_Ideographs_Block.Unicode_Block( { F900 - FAFF } $0, $2000000000000000 );
    B_Alphabetic_Presentation_Forms_Block.Unicode_Block( { FB00 - FB4F } $0, $4000000000000000 );
    B_Arabic_Presentation_Forms_A_Block.Unicode_Block( { FB50 - FDFF } $0, $8000000000000000 );
    B_Combining_Half_Marks_Block.Unicode_Block( { FE20 - FE2F } $1, $0);
    B_CJK_Compatibility_Forms_Block.Unicode_Block( { FE30 - FE4F } $2, $0);
    B_Small_Form_Variants_Block.Unicode_Block( { FE50 - FE6F } $4, $0);
    B_Arabic_Presentation_Forms_B_Block.Unicode_Block( { FE70 - FEFE } $8, $0);
    B_Halfwidth_And_Fullwidth_Forms_Block.Unicode_Block( { FF00 - FFEF } $10, $0);
    B_Specials_Block.Unicode_Block( { FEFF and FFF0 - FFFF } $20, $0);
    B_Tibetan_Block.Unicode_Block( { 0F00 - 0FBF } $40, $0);
  End.



