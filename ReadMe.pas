(*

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

  You should have received a copy of the GNU General Public License
  along with this program; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307 USA

  How To Compile...

    Turbo Pascal - The code must be compiled with the link buffer on disk.  I
                   also suggest 8087 code (and emulation) and the use of
                   overlays.  It's best to use the command line compiler in
                   the code directory.

      16bit> TPC filename.pas /L /$O+ /$G+ /$E+ /$N+

    Speed Pascal/2 - The code is best compiled in the IDE.  Set the stack size
                     to 256 and the heap size to 8192 or higher.  For the
                     truecolor code use "PM applications".

    Virtual Pascal - The code is best compiled in the IDE.  Set the stack size
                     to 64000 or higher.  Set the application to "Compatible
                     with GUI"

    Free Pascal - The code is best compiled in the code directory with the
                  command line compiler. If you're compiling on OS/2 or
                  EComStation, I recommend using the "Build all" option (-B)
                  otherwise early versions of the compiler may crash with an
                  EConvertError.
                  (Note:  This is a compiler error beyond my control.)

      32bit> FPC filename.pas -Se -gl -B
      64bit> ppcrossx64 filename.pas -Se -gl

    Delphi - The code is best compiled in the code directory with the command
             line compiler.

      Dcc32 filename.pas

  History.
    While beta testing the SpeedPascal/2 project for OS/2, I was asked if I
    could clone the Turbo Pascal graphic units for the platform as there was
    some great demand for one.  I investigate further and discovered that
    while it was possible to do a version that would work in the OS/2 full-
    screen text mode, what everyone really wanted was a DIVE version for the
    GUI.  Further documentation on DIVE was very sparce, and going to the OS/2
    forums was a complete waste of time as the Window trolls had taken them
    over and were providing false information in their effort to undermine
    OS/2 development.  As a result it took me a few years to work the DIVE
    system on my own.  By the time I had it figured out, Speedsoft had ceased
    development entirely.  Fortunately a friend pointed me in the direction of
    Virtual Pascal to which I eventually ported my code.  By this time, though
    IBM had announced that they were going to discountinue OS/2 and I looked
    around for a new platform to work with.  Enter BeOS: An exciting new plat-
    form that blew all the other platforms away!  Excitedly, I started work
    porting my code to the new platform, only to have to stop when BeOS was
    sold and that operating system was also discontinued.  With much
    reluctance, I decided to port my code over to Windows, which I soon
    discovered to be a total mess of an operating system (until Windows-XP
    came along). Finally, I ported my code to Linux, which over the years has
    grown to be a much better operating system than all the others. (With the
    possible exception of BeOS)


  Authors:
    Paul Renaud - prenaud167@yahoo.com

*)
