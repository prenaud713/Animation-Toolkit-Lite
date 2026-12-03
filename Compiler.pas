{ This code segment holds special compiler directives designed to identify the specific compilers and
  the features that these compilers offer.  }

  {$UnDef ObjectSupport}
  { Figure out which compiler we're using and the features }
  { First check for Speed Pascal/2 }
  {$IfDef Speed}
   { Both Speed Pascal/2 and Sibyl share same compiler ancestory, but aren't identical }
    {$Define SpeedPascal}
   { Speed Pascal/2 goes up to version 2.0 }
    {$IfDef Sibyl}
      This should not be defined yet.
    {$EndIf}
   { Not entirely sure how to identify sibyl yet, but have noticed differences in the compilers. }
   { Sibyl starts at version 3.0 as far as I know. }
    {$IfDef Ver30}
      {$Define Sibyl}
    {$EndIf} {ver30}
    {$Define ObjectSupport}
    {$Define UseAssembler}
    {$Define ClassSupport}
    {$Define CPU32}
  {$Else}
   { Next check for Virtual Pascal }
    {$IfDef VirtualPascal}
     { Using Virtual Pascal, use normal identifier }
      {$Define ObjectSupport}
      {$Define UseAssembler}
      {&Delphi+} {Enable Delphi syntax}
      {$Define ClassSupport}
      {$Define CPU32}
    {$Else}
     { Next check for Free Pascal }
      {$IfDef FPC}
        {$IfDef FreePascal}
          This should not be defined yet.
        {$EndIf}
        {$Define FreePascal}
        {$Define ObjectSupport}
        {$Define UseAssembler}
       { See if using the old version of FreePascal }
        {$UnDef OldFreePascal}
        {$IfDef Ver3}
         { Turn on exception handling }
          {$ModeSwitch Exceptions+}
        {$Else}
        {$IfDef Ver2}
         {$Mode ObjFpc} {This might fail }
        {$Else}
         {$Define OldFreePascal}
        {$EndIf} {Ver2}
        {$EndIf} {Ver3}
      {$Else}
       { Next check for Turbo Pascal }
        {$IfDef TurboPascal}
          This should not be defined yet.
        {$EndIf} {TP}
        {$IfDef Ver40}
          {$Define TurboPascal}
        {$EndIf} {Ver40}
        {$IfDef Ver50}
          {$Define TurboPascal}
        {$EndIf} {Ver50}
        {$IfDef Ver55}
          {$Define TurboPascal}
          {$Define ObjectSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver55}
        {$IfDef Ver60}
          {$Define TurboPascal}
          {$Define ObjectSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver60}
       { Next check for Delphi, I have no idea if this will work. }
        {$IfDef Delphi}
          This should not be defined yet.
        {$EndIf} {Delphi}
        {$IfDef Ver70} {Assuming Delphi}
        {$Define Delphi}
          {$Define ObjectSupport}
          {$Define ClassSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver70}
        {$IfDef Ver80} {Assuming Delphi}
          {$Define Delphi}
          {$Define ObjectSupport}
          {$Define ClassSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver80}
        {$IfDef Ver90} {Assuming Delphi}
          {$Define Delphi}
          {$Define ObjectSupport}
          {$Define ClassSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver90}
        {$IfDef Ver100} {Assuming Delphi}
          {$Define Delphi}
          {$Define ObjectSupport}
          {$Define ClassSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver10.0}
        {$IfDef Ver110} {Assuming Delphi}
          {$Define Delphi}
          {$Define ObjectSupport}
          {$Define ClassSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver11.0}
        {$IfDef Ver120} {Delphi4 - The only version I ever tested }
          {$Define Delphi}
          {$Define ObjectSupport}
          {$Define ClassSupport}
          {$Define UseAssembler}
        {$EndIf} {Ver12.0}
      {$EndIf} {FPC}
    {$EndIf} {VP}
  {$EndIf} {SP}

 { Combine windows platforms }
  {$IfDef Windows32}
    {$IfNDef Speed}
      This should not be defined yet.
    {$Else}
      {$UnDef Windows32}
    {$EndIf} {speed}
  {$EndIf} {Windows32}
  {$IfDef Win32}
    {$Define Windows32}
    {$UnDef Windows64}
    {$UnDef WindowsCE}
    {$Define WindowsAll}
  {$Else}
    {$IfDef Win95}
      {$Define Windows32}
      {$UnDef Windows64}
      {$UnDef WindowsCE}
      {$Define WindowsAll}
    {$Else}
      {$UnDef Windows32}
      {$UnDef Windows64}
      {$UnDef WindowsCE}
      {$UnDef WindowsAll}
    {$EndIf}
    {$IfDef Win64}
      {$Define Windows64}
      {$Define WindowsAll}
    {$EndIf} {Win64}
    {$IfDef WinCE}
      {$Define WindowsCE}
      {$Define WindowsAll}
    {$EndIf} {WinCE}
  {$EndIf} {Win32}
 { Combine the windows platform }
  {$IfDef Windows32}
    {$Define WindowsAll}
  {$Else}
    {$IfDef Windows64}
      {$Define WindowsAll}
    {$EndIf} {Windows64}
  {$EndIf} {Windows32}

 { Determines which Intel/AMD assembler code to use }
  {$IfDef BeOS}
    {$IfDef CPUI386}
      {$Define Intel32} { Code currently only supports BeOS on Intel }
    {$Else}
      {$UnDef Intel32}
      {$IfDef CPUAMD64}
        {$Define AMD64} { This would actually be Haiku-64 }
      {$Else}
        {$UnDef AMD64}
      {$EndIf} {CPUAMD64}
    {$EndIf} {CPUI386}
  {$Else}
    {$IfDef OS2}
      {$IfDef CPU32}
        {$Define Intel32}
      {$Else}
        {$Define Intel16}
      {$EndIf} {CPU32}
    {$Else}
      {$IfDef Linux}
{Change}
        {$IfDef CPU32}
          {$Define Linux32}
        {$Else}
          {$IfDef CPU64}
            {$Define Linux64}
          {$Else}
            {$UnDef Linux64}
          {$EndIf} {CPU64}
          {$UnDef Linux32}
        {$EndIf} {CPU32}
        {$IfDef CPUI386}
          {$Define Intel32}
        {$Else}
          {$IfDef CPU86} {VP}
            {$Define Intel32}
          {$Else}
            {$UnDef Intel32}
            {$IfDef CPUAMD64}
              {$Define AMD64}
            {$Else}
              {$UnDef AMD64}
              {$IfDef CPUIA64}
                {$Define Intel64}
              {$Else}
                {$IfDef CPUPowerPC64}
                  {$Define PPC64}
                {$Else}
                  {$UnDef PPC64}
                {$EndIf} {CPUPowerPC64}
              {$EndIf} {CPUIA64}
            {$EndIf} {CPUAMD64}
          {$EndIf} {CPU86}
        {$EndIf} {CPUI386}
{Change}
      {$Else}
        {$IfDef Win95}
          {$Define Intel32}
        {$Else}
          {$IfDef Win32}
            {$Define Intel32}
          {$Else}
            {$IfDef Win64}
              {$Define AMD64}
              {$UnDef Intel32}
            {$Else}
              {$UnDef Intel32}
            {$EndIf} {Win64}
          {$EndIf} {Win32}
        {$EndIf} {Win95}
      {$EndIf} {Linux}
    {$EndIf} {OS2}
  {$EndIf} {BeOS}
  {$IfDef TurboPascal}
    {$F+} { Set all routines to use far call model }
    {$Define Intel16}
    {$Define CPU16}
  {$EndIf} {MSDos}

  { Determine which ARM assembler code to use }
  {$IfDef CPUArm}
    {$Define ARM}
    {$Define Arm32}
    {$UnDef Arm64}
    {$Align 4} {ARM cpus prefer data alignment on 32-bit boundaries }
  {$Else}
    {$IfDef CPUAArch64}
      {$Define ARM}
      {$UnDef Arm32}
      {$Define Arm64}
      {$Align 4} {ARM cpus prefer data alignment on 32-bit boundaries }
    {$Else}
      {$IfDef FreePascal}
        {$ASMMode Intel}  { Set assembly mode to Intel }
      {$EndIf} {FP}
    {$EndIf} {CPUArm64}
  {$EndIf} {CPUArm}

  { For Delphi, we should define GUI for non console type applications. }
  {$IfDef Delphi}
    {$IfDef Console}
      {$UnDef GUI}
    {$Else} {Console}
      {$Define GUI}
    {$EndIf} {Console}
    {$H-} { Use ShortStrings for Delphi for compatability }
    {$Optimization Off} { Turn off optimization to bypass error C1127 under Delphi }
  {$EndIf} {Delphi}

  { Determine what way the processor stores numbers }
  {$IfDef AMD64}
   {$Define Little_Endian}
   {$UnDef Big_Endian}
  {$Else}
   {$IfDef Intel32}
    {$Define Little_Endian}
    {$UnDef Big_Endian}
   {$Else}
    {$IfDef Intel16}
     {$Define Little_Endian}
     {$UnDef Big_Endian}
    {$Else}
     {$IfDef Arm32}
      {$Define Little_Endian}
      {$UnDef Big_Endian}
     {$Else}
      {$IfDef Arm64}
       {$Define Little_Endian}
       {$UnDef Big_Endian}
      {$Else}
       Unfinished.
      {$EndIf} {Arm64}
     {$EndIf} {Arm32}
    {$EndIf} {Intel16}
   {$EndIf} {Intel32}
  {$EndIf} {AMD64}

  { Turn on smartlinking to reduce size }
  {$IfDef FreePascal}
   {$SmartLink On}
   {$Define XLongInteger}
  {$Else}
   {$IfDef Delphi}
    {$Define XLongInteger}
   {$Else}
    {$UnDef XLongInteger}
   {$EndIf} {D}
  {$EndIf} {FP}

 { The ARM assembler only handles one floating point code type at a time }
  {$IfDef CPUARM}
   {$IfDef ARM32}
    {$FPUType VFPV2} {Soft,FPA,FPA10,FPA11,VFPV2,VFPV3,VFPV3_D16}
    {$Define VFP}
   {$ELSE}
    Unfinished.
   {$EndIf} {ARM32}
  {$EndIf} {CPUARM}

 { This switch generates extra debugging code globally, normally this should be undefined }
  {$UnDef ErrorDialog}

 { This switch turns on entry and exit code tracing }
  {$UnDef PTrace}
  {$Define noPTrace}

  {Done}

