# Animation-Toolkit-Lite
The small version of the Pascal Animation toolkit

  The purpose of this project began as an attempt to create a multi-
     threadable Graphic and 3D environment for OS/2 using DIVE.
    (Also backwards compatible with DOS)
    Before the creation of this, the only 3D environment available on the
    platform was OpenGL, which due to it's limitations, wasn't really viable
    in a multi-threaded environment.
    I had found that the threads were all clashing together to work on the
    same canvas instead of each operating on a seperate canvas as was needed
    for my project.  And modifying OpenGl to operate the way I needed it to
    proved to be either unworkable or introduced too much overhead for any
    kind of efficiency.
    Also OpenGL's limitations with it's texture's dimensions proved to be
    another problem.

    Features:
      supports two graphic systems.  8bit and TrueColor
         (Only the 8 bit system supports DOS)
      Supports Multiple threads.
      Supports many compilers.
        Speed Pascal/2 for OS/2 and Windows.
        Virtual Pascal on OS/2, Linux & Windows.
        Free Pascal on OS/2, Linux & Windows
        Delphi on Windows
        Turbo Pascal on DOS

    Testing:
      The code was originally tested in OS/2 version 4.0 and then
      later refined to work with OS/2 version 4.5 on a duel processor system.
      ( An old salvaged IBM PC Server 320 equipped with two pentium 90-mhz )
      Currently it's tested with OS/2 versions 4 & EComstation versions 1.2.
      It's also tested in Windows95, Windows98, Windows7 & Windows10.  It's
      tested with Suse Linux 8.0, 10,11, 13 and OpenSuse Leap.  It's tested
      with DOS 6.2.

    Requirements

      DOS - Needs CGA, EGA, VGA or VESA video card to run.  It will need
            extended memory and drivers for all but the smallest of programs.

      OS/2 - Needs version 3+ with DIVE installed to compile or run.

      BeOS - Discontinued due to the company being bought out.
        See Haiku (Clone of BeOS)

      Windows - Needs Window95+ minimum with DirectDraw and DirectSound.

      Linux - Will require additional libraries to work.
              X11 for screen access & ALSA for sound access.
                Needs LibX11-devel installed for compiling screen access.
                Needs alsa-devel installed for compiling sound access.
                Needs pthread-stubs-devel for using posix threads.
                Needs openal-soft-devel if using OpenAL unit. (optional)

  Some of these units and programs are distributed under the GNU General
  Public License while other units are distributed with copyrights giving
  rights for free use.
  
