\ $Id: devel/~ygrek/lib/sys/pipe.f,v since-57cd316 2009/05/13 05:52:58 ygreks Exp $
\ CREATE-ANON-PIPE ( -- hRead hWrite ior )

REQUIRE [UNDEFINED] lib/include/tools.f

[DEFINED] WINAPI: [IF]

S" ~ygrek/lib/win/pipes.f" INCLUDED

[ELSE]

: CREATE-ANON-PIPE ( -- hRead hWrite ior ) 0 0 (( SP@ )) pipe ?ERR NIP ;

[THEN]
