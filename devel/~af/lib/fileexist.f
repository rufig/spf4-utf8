\ $Id: devel/~af/lib/fileexist.f,v since-d2ef447 2002/06/18 14:50:22 anfilat Exp $
WINAPI: GetFileAttributesA   KERNEL32.DLL

: FileExist ( addr u -- flag )
  DROP GetFileAttributesA -1 <>
;
